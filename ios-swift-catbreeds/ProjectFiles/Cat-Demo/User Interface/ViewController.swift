// Copyright © 2021 Intuit, Inc. All rights reserved.
import UIKit

class ViewController: UIViewController {
    @IBOutlet var tableView: UITableView!
    
    let viewModel = ViewModel(networkManager: Network())
    let searchController = UISearchController(searchResultsController: nil)
    var filteredBreeds: [CatBreed] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.tableView.dataSource = self
        self.tableView.delegate = self
        
        self.viewModel.catDataDelegate = self
        self.viewModel.getBreeds()

        searchController.searchResultsUpdater = self
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = "Search Breeds"
        title = "Cat Breeds"
        navigationItem.searchController = searchController
        definesPresentationContext = true
    }
}

// MARK: -
// MARK: TableView Delegate Methods
extension ViewController: UITableViewDataSource, UITableViewDelegate {
    private var isFiltering: Bool {
        return !(searchController.searchBar.text?.isEmpty ?? true)
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if isFiltering {
            return filteredBreeds.count
        }
        return viewModel.catBreeds?.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "catBreed") else {
            return UITableViewCell()
        }
        
        let breed: CatBreed?
        if isFiltering {
            breed = filteredBreeds[indexPath.row]
        } else {
            breed = viewModel.catBreeds?[indexPath.row]
        }

        cell.textLabel?.text = breed?.name
        cell.textLabel?.font = UIFont.systemFont(ofSize: 24, weight: .semibold)
        
        cell.detailTextLabel?.text = breed?.description
        cell.textLabel?.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        
        cell.textLabel?.numberOfLines = 1
        cell.detailTextLabel?.numberOfLines = 2
        cell.accessoryType = .disclosureIndicator
        return cell
    }
    
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
           viewModel.willDisplayRow(at: indexPath)
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath)  {
        let breed: CatBreed?
        if isFiltering {
            breed = filteredBreeds[indexPath.row]
        } else {
            breed = viewModel.catBreeds?[indexPath.row]
        }

        guard let cat = breed, let _ = cat.id else {
            return
        }
        //
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
            if let detailVC = storyboard.instantiateViewController(withIdentifier: "CatBreedViewController") as? CatBreedViewController {
                detailVC.breed = cat
                detailVC.viewModel = viewModel
                navigationController?.pushViewController(detailVC, animated: true)
            }
    }
    
}

// MARK: -
// MARK: Cat Data Model Delegate Methods
extension ViewController: CatDataDelegate {
    func breedsChangedNotification() {
        DispatchQueue.main.async {
            if let breeds = self.viewModel.catBreeds {
                self.filteredBreeds = breeds
            } else {
                self.filteredBreeds = []
            }
            self.tableView.reloadData()
        }
    }
}

// MARK: Search Results Updating
extension ViewController: UISearchResultsUpdating {
    func updateSearchResults(for searchController: UISearchController) {
        guard let searchText = searchController.searchBar.text,
              let breeds = viewModel.catBreeds else {
            filteredBreeds = viewModel.catBreeds ?? []
            tableView.reloadData()
            return
        }

        if searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            filteredBreeds = breeds
        } else {
            filteredBreeds = breeds.filter { breed in
                let name = breed.name ?? ""
                return name.range(of: searchText, options: .caseInsensitive) != nil
            }
        }

        tableView.reloadData()
    }
}
