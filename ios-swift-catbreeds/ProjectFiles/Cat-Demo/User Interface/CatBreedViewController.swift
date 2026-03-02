//
//  CatBreedViewController.swift
//  Cat-Demo
//
//  Created by Aayush Raghuvanshi on 2/24/26.
//

import Foundation
import UIKit

class CatBreedViewController: UIViewController {
    
    var breed: CatBreed?
    var catImage: UIImage?
    var viewModel: ViewModel?

    
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var temperamentLabel: UILabel!
    @IBOutlet weak var lifeSpanLabel: UILabel!
    @IBOutlet weak var imageView: UIImageView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.viewModel?.catImageDataDelegate = self
        setUpUI()
        
    }
    func setUpUI(){
        nameLabel.text = "Name: \(breed?.name ?? "Breed Name")"
        descriptionLabel.text = "Description: \(breed?.description ?? "Breed Details")"
        temperamentLabel.text = "Temperament: \(breed?.temperament ?? "Breed Temperament")"
        lifeSpanLabel.text = "Life Span: \(breed?.life_span ?? "Breed Life Span")"
        title = "Breed Details"

        guard let cat = breed, let catId = cat.id else{return}
        viewModel?.getCatImage(breedId: catId)
        
    }
}
extension CatBreedViewController: CatImageDataDelegate {
    func imageChangedNotification() {
        DispatchQueue.main.async {
            self.imageView.contentMode = .scaleAspectFit
            self.imageView.image = self.viewModel?.catImage
        }
    }    
}
