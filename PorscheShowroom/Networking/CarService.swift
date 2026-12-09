import Foundation

protocol CarServicing {
    func fetchModels(year: Int, completion: @escaping (Result<[CarModel], Error>) -> Void)
}

final class CarService: CarServicing {
    private let session: URLSession
    private let make = "porsche"

    init(session: URLSession = .shared) {
        self.session = session
    }

    // MARK: - Models

    func fetchModels(year: Int, completion: @escaping (Result<[CarModel], Error>) -> Void) {
        var components = URLComponents()
        components.scheme = "https"
        components.host = "vpic.nhtsa.dot.gov"
        components.path = "/api/vehicles/GetModelsForMakeYear/make/\(make)/modelyear/\(year)"
        components.queryItems = [URLQueryItem(name: "format", value: "json")]

        guard let url = components.url else {
            completion(.failure(NetworkError.invalidURL))
            return
        }

        request(url, as: ModelsResponse.self) { result in
            switch result {
            case .success(let response):
                completion(.success(response.results))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }

    // MARK: - Request

    private func request<T: Decodable>(_ url: URL, as type: T.Type, completion: @escaping (Result<T, Error>) -> Void) {
        session.dataTask(with: url) { data, response, error in
            if let error {
                completion(.failure(error))
                return
            }
            guard let http = response as? HTTPURLResponse else {
                completion(.failure(NetworkError.invalidResponse))
                return
            }
            guard (200..<300).contains(http.statusCode) else {
                completion(.failure(NetworkError.badStatus(http.statusCode)))
                return
            }
            guard let data else {
                completion(.failure(NetworkError.noData))
                return
            }
            do {
                let decoded = try JSONDecoder().decode(T.self, from: data)
                completion(.success(decoded))
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }
}
