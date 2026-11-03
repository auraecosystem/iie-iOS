// Copyright @ MyScript. All rights reserved.

import Foundation
import Combine

/// This class is the ViewModel of the PartTypesTableViewController. It handles all its business logic.

class PartTypesViewModel {

    // MARK: Published Properties

    @Published var model: PartTypesModel?
    @Published var createBarButtonItemEnabled: Bool = false
    @Published var selectedPartType: PartTypeCreationModel?

    // MARK: Properties

    var engine: IINKEngine?
    var selectedIndexPath: IndexPath?
    private var cancelBarButtonItemEnabled: Bool = true
    private var onNewPackage: Bool = false
    weak var delegate: PartTypesViewControllerDisplayLogic?

    private static let newPartType = "Raw Content"
    // Languages proposed for text recognition when creating a new part, with their configuration profile
    private static let newPartLanguages: [(label: String, code: String, profile: String)] = [
        (label: "Latin", code: "mul_Latn", profile: "multiple_languages"),
        (label: "Chinese", code: "zh", profile: "chinese_languages")
    ]

    // MARK: Init

    init(engine:IINKEngine?, cancelEnabled: Bool, onNewPackage: Bool) {
        self.engine = engine
        self.onNewPackage = onNewPackage
        self.cancelBarButtonItemEnabled = cancelEnabled
    }

    // MARK: Business Logic

    func loadData() {
        let createBarButtonItem = UIBarButtonItem(title: "Create", style: .plain, target: self, action: #selector(create))
        createBarButtonItem.isEnabled = false
        var cancelBarButtonItem: UIBarButtonItem? = nil
        if cancelBarButtonItemEnabled {
            cancelBarButtonItem = UIBarButtonItem(title: "Cancel", style: .plain, target: self, action: #selector(cancel))
        }
        let partTypeModels: [PartTypeModel] = self.newPartTypeModels()
        self.model = PartTypesModel(partTypes: partTypeModels,
                                    createBarButtonItem: createBarButtonItem,
                                    cancelBarButtonItem: cancelBarButtonItem)
    }

    private func newPartTypeModels() -> [PartTypeModel] {
        guard engine?.supportedPartTypes.contains(Self.newPartType) == true else {
            return []
        }
        return Self.newPartLanguages.map { language in
            PartTypeModel(partType: Self.newPartType,
                          configuration: language.profile,
                          displayName: "\(language.label) (\(language.code))")
        }
    }

    func selectElement(indexPath: IndexPath) {
        if self.model?.partTypes.count ?? 0 > indexPath.row {
            if let selectedIndexPath = self.selectedIndexPath {
                // deselect old partType
                self.model?.partTypes[selectedIndexPath.row].selected = false
            }
            self.selectedIndexPath = indexPath
            self.createBarButtonItemEnabled = true
            // select new partType
            self.model?.partTypes[indexPath.row].selected = true
        }
    }

    @objc private func create() {
        if let selectedIndexPath = self.selectedIndexPath,
           let partType = self.model?.partTypes[selectedIndexPath.row] {
            self.selectedPartType = PartTypeCreationModel(partType: partType, onNewPackage: self.onNewPackage)
        }
    }

    @objc private func cancel() {
        self.delegate?.cancel()
    }

}
