enum AppUtilitySheetRoute: String, Identifiable {
    case settings
    case inspectionSettings
    case playerRecord

    var id: String { rawValue }
}
