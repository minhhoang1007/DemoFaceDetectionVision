//
//  ViewController.swift
//  DemoFaceDetectionVision
//
//  Created by Pham Minh Hoang on 10/03/2022.
//

import AnalyticsFramework
import UIKit
import Vision

class ViewController: UIViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    @IBOutlet var imageView: UIImageView!
    var imagePicker = UIImagePickerController()
    var imageOrientation = CGImagePropertyOrientation(.up)

    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        demoFramework()
        loadImage()
    }

    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }

    private func loadImage(imagePick: UIImage = UIImage(named: "gallery")!) {
        imageView.image = imagePick
        imageView.contentMode = .scaleAspectFit
        imageOrientation = CGImagePropertyOrientation(imagePick.imageOrientation)

        guard let cgImage = imagePick.cgImage else { return }

        setupVision(image: cgImage)
    }

    private func setupVision(image: CGImage) {
        let faceDetectionRequest = VNDetectFaceRectanglesRequest(completionHandler: handleFaceDectectionRequest)

        let imageRequestHandler = VNImageRequestHandler(cgImage: image, orientation: imageOrientation, options: [:])

        do {
            try imageRequestHandler.perform([faceDetectionRequest])
        } catch let error as NSError {
            print(error)
            return
        }
    }

    private func handleFaceDectectionRequest(request: VNRequest?, error: Error?) {
        if let requestError = error as NSError? {
            print(requestError)
            return
        }

        guard let image = imageView.image else { return }
        guard let cgImage = image.cgImage else { return }

        let imageRect = determineScale(cgImage: cgImage, imageViewFrame: imageView.frame)

        imageView.layer.sublayers = nil

        if let results = request?.results as? [VNFaceObservation] {
            for observation in results {
                let faceRect = convertUnitToPoint(originalImageRect: imageRect, targetRect: observation.boundingBox)

                let emojiRect = CGRect(x: faceRect.origin.x, y: faceRect.origin.y - 5, width: faceRect.size.width, height: faceRect.size.height + 5)

                let textLayer = CATextLayer()
                textLayer.string = "😎"
                textLayer.fontSize = faceRect.width
                textLayer.frame = emojiRect
                textLayer.contentsScale = UIScreen.main.scale
                textLayer.backgroundColor = UIColor.red.cgColor

                imageView.layer.addSublayer(textLayer)
            }
        }
    }

    private func demoFramework() {
        let analytics = Analytics()
        analytics.log(message: "Demo Framework")
    }

    @IBAction func setPicture(_: Any) {
        if UIImagePickerController.isSourceTypeAvailable(.photoLibrary) {
            imagePicker.delegate = self
            imagePicker.sourceType = .photoLibrary
            imagePicker.allowsEditing = false

            present(imagePicker, animated: true, completion: nil)
        }
    }

    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
        picker.dismiss(animated: true, completion: nil)
        if let image = info[UIImagePickerController.InfoKey.originalImage] as? UIImage {
            imageView.image = image
            loadImage(imagePick: image)
        }
    }
}
