// Copyright © 2021 Intuit, Inc. All rights reserved.
import Foundation
import UIKit

/// Basic Delegate interface to send messages
protocol CatDataDelegate {
    func breedsChangedNotification()
}
protocol CatImageDataDelegate{
    func imageChangedNotification()
}

/// View model
class ViewModel {
    var catDataDelegate: CatDataDelegate?
    var catImageDataDelegate: CatImageDataDelegate?
    private var currentPage: Int = 0
    private let pageSize: Int = 20
    private var isLoading: Bool = false
    private var hasMore: Bool = true
    let networkManager: Networking
    
    init(networkManager: Networking) {
        self.networkManager = networkManager
    }
    
    /// Array of cat breeds
    var catBreeds: [CatBreed]? {
        didSet {
            self.catDataDelegate?.breedsChangedNotification()
        }
    }
    
    /// Image of the cat
    var catImage: UIImage? {
        didSet {
            self.catImageDataDelegate?.imageChangedNotification()
        }
    }
    
    /// Get the breeds
    func getBreeds() {
        currentPage = 0
        hasMore = true
        isLoading = false
        DispatchQueue.main.async {
            self.catBreeds = []
        }
        loadNextPage()
    }
    
    func willDisplayRow(at indexPath: IndexPath) {
        loadMoreIfNeeded(currentIndex: indexPath.row)
    }
    
    /// Call this from willDisplay or when a cell at index is about to appear
        func loadMoreIfNeeded(currentIndex: Int) {
            let count = catBreeds?.count ?? 0
            // If list is empty, trigger a load immediately
            if count == 0 {
                loadNextPage()
                return
            }
            let thresholdIndex = max(0, count - 2)
            if currentIndex >= thresholdIndex {
                loadNextPage()
            }
        }
    /// Load next page and append to existing list
        func loadNextPage() {
            guard !isLoading, hasMore else { return }
            isLoading = true
            self.networkManager.fetchCatBreeds(page: currentPage, limit: pageSize) { [weak self] result in
                guard let self = self else { return }
                DispatchQueue.main.async {
                    self.isLoading = false
                    switch result {
                    case .success(let breeds):
                        if breeds.isEmpty {
                            self.hasMore = false
                            return
                        }
                        if self.catBreeds == nil { self.catBreeds = [] }
                        self.catBreeds?.append(contentsOf: breeds)
                        self.currentPage += 1
                    case .failure(let error):
                        print(error)
                    }
                }
            }
        }

    func getCatImage(breedId: String) {
        self.networkManager.fetchCatImage(breedId: breedId) { (result) in
            switch result
            {
            case .success(let image):
                self.catImage = image
                
            case .failure(let error):
                print(error)
            }
        }
    }
}
