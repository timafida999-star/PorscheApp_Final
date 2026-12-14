import Foundation

final class MockCarService: CarServicing {
    func fetchModels(year: Int, completion: @escaping (Result<[CarModel], Error>) -> Void) {
        completion(.success(CarModel.samples))
    }

    func fetchRecalls(model: String, year: Int, completion: @escaping (Result<[Recall], Error>) -> Void) {
        completion(.success(Recall.samples))
    }

    func fetchSummary(for model: CarModel, completion: @escaping (Result<WikiSummary, Error>) -> Void) {
        completion(.success(WikiSummary.sample))
    }
}
