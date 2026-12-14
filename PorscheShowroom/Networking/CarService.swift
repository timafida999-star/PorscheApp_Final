import Foundation

protocol CarServicing {
    func fetchModels(year: Int, completion: @escaping (Result<[CarModel], Error>) -> Void)
    func fetchRecalls(model: String, year: Int, completion: @escaping (Result<[Recall], Error>) -> Void)
    func fetchSummary(for model: CarModel, completion: @escaping (Result<WikiSummary, Error>) -> Void)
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
            completion(result.map { $0.results })
        }
    }

    // MARK: - Recalls

    func fetchRecalls(model: String, year: Int, completion: @escaping (Result<[Recall], Error>) -> Void) {
        var components = URLComponents()
        components.scheme = "https"
        components.host = "api.nhtsa.gov"
        components.path = "/recalls/recallsByVehicle"
        components.queryItems = [
            URLQueryItem(name: "make", value: make),
            URLQueryItem(name: "model", value: model),
            URLQueryItem(name: "modelYear", value: String(year))
        ]

        guard let url = components.url else {
            completion(.failure(NetworkError.invalidURL))
            return
        }

        request(url, as: RecallsResponse.self) { result in
            completion(result.map { $0.results })
        }
    }

    // MARK: - Wikipedia

    func fetchSummary(for model: CarModel, completion: @escaping (Result<WikiSummary, Error>) -> Void) {
        var components = URLComponents()
        components.scheme = "https"
        components.host = "en.wikipedia.org"
        components.path = "/api/rest_v1/page/summary/\(model.wikipediaTitle)"

        guard let url = components.url else {
            completion(.failure(NetworkError.invalidURL))
            return
        }

        request(url, as: WikiSummary.self, completion: completion)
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
