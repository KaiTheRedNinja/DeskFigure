/// Non-comprehensive list of element attributes.
public enum ElementAttribute: String {
    // Informational attributes.
    case role = "AXRole"
    case subrole = "AXSubrole"
    case roleDescription = "AXRoleDescription"
    case title = "AXTitle"
    case description = "AXDescription"
    case help = "AXHelp"

    // Hierarchical relationship attributes.
    case parentElement = "AXParent"
    case childElements = "AXChildren"
    case childElementsInNavigationOrder = "AXChildrenInNavigationOrder"
    case selectedChildrenElements = "AXSelectedChildren"
    case visibleChildrenElements = "AXVisibleChildren"
    case windowElement = "AXWindow"
    case topLevelElement = "AXTopLevelUIElement"
    case titleElement = "AXTitleUIElement"
    case servesAsTitleForElement = "AXServesAsTitleForUIElement"
    case linkedElements = "AXLinkedUIElements"
    case sharedFocusElements = "AXSharedFocusElements"
    case focusableAncestor = "AXFocusableAncestor"

    // Visual state attributes.
    case isEnabled = "AXEnabled"
    case isFocused = "AXFocused"
    case position = "AXPosition"
    case size = "AXSize"
    case frame = "AXFrame"

    // Value attributes.
    case value = "AXValue"
    case valueDescription = "AXValueDescription"
    case minValue = "AXMinValue"
    case maxValue = "AXMaxValue"
    case valueIncrement = "AXValueIncrement"
    case valueWraps = "AXValueWraps"
    case allowedValues = "AXAllowedValues"
    case placeholderValue = "AXPlaceholderValue"

    // Text-specific attributes.
    case selectedText = "AXSelectedText"
    case selectedTextRange = "AXSelectedTextRange"
    case selectedTextRanges = "AXSelectedTextRanges"
    case visibleTextRange = "AXVisibleTextRange"
    case numberOfCharacters = "AXNumberOfCharacters"
    case sharedTextElements = "AXSharedTextUIElements"
    case sharedCharacteRange = "AXSharedCharacterRange"
    case insertionPointLineNumber = "AXInsertionPointLineNumber"

    // Top-level element attributes.
    case isMain = "AXMain"
    case isMinimized = "AXMinimized"
    case closeButton = "AXCloseButton"
    case zoomButton = "AXZoomButton"
    case minimizeButton = "AXMinimizeButton"
    case toolbar = "AXToolbarButton"
    case fullScreenButton = "AXFullScreenButton"
    case proxy = "AXProxy"
    case growArea = "AXGrowArea"
    case isModal = "AXModal"
    case defaultButton = "AXDefaultButton"
    case cancelButton = "AXCancelButton"

    // Menu-specific attributes.
    case menuItemCmdChar = "AXMenuItemCmdChar"
    case menuItemCmdVirtualKey = "AXMenuItemCmdVirtualKey"
    case menuItemCmdGlyph = "AXMenuItemCmdGlyph"
    case menuItemCmdModifiers = "AXMenuItemCmdModifiers"
    case menuItemMarkChar = "AXMenuItemMarkChar"
    case menuItemPrimaryElement = "AXMenuItemPrimaryUIElement"

    // Attributes specific to application elements.
    case menuBar = "AXMenuBar"
    case windows = "AXWindows"
    case frontmostWindow = "AXFrontmost"
    case hidden = "AXHidden"
    case mainWindow = "AXMainWindow"
    case focusedWindow = "AXFocusedWindow"
    case focusedElement = "AXFocusedUIElement"
    case extrasMenuBar = "AXExtrasMenuBar"

    // Table attributes.
    case rows = "AXRows"
    case visibleRows = "AXVisibleRows"
    case selectedRows = "AXSelectedRows"
    case columns = "AXColumns"
    case visibleColumns = "AXVisibleColumns"
    case selectedColumns = "AXSelectedColumns"
    case selectedCells = "AXSelectedCells"
    case sortDirection = "AXSortDirection"
    case columnHeaderElements = "AXColumnHeaderUIElements"
    case index = "AXIndex"
    case disclosing = "AXDisclosing"
    case disclosedRows = "AXDisclosedRows"
    case disclosedByRow = "AXDisclosedByRow"

    // Role-specific attributes.
    case horizontalScrollBar = "AXHorizontalScrollBar"
    case verticalScrollBar = "AXVerticalScrollBar"
    case orientation = "AXOrientation"
    case header = "AXHeader"
    case edited = "AXEdited"
    case tabs = "AXTabs"
    case overflowButton = "AXOverflowButton"
    case fileName = "AXFilenameAttribute"
    case expanded = "AXExpanded"
    case selected = "AXSelected"
    case splitters = "AXSplitters"
    case contents = "AXContents"
    case nextContents = "AXNextContents"
    case previousContents = "AXPreviousContents"
    case document = "AXDocument"
    case incrementer = "AXIncrementer"
    case decrementButton = "AXDecrementButton"
    case incrementButton = "AXIncrementButton"
    case columnTitle = "AXColumnTitle"
    case url = "AXURL"
    case labelValue = "AXLabelValue"
    case shownMenuElement = "AXShownMenuUIElement"
    case focusedApplication = "AXFocusedApplication"
    case elementBusy = "AXElementBusy"
    case alternateUIVisible = "AXAlternateUIVisible"
    case isApplicationRunning = "AXIsApplicationRunning"
    case searchButton = "AXSearchButton"
    case clearButton = "AXClearButton"

    // Level indicator attributes.
    case warningValue = "AXWarningValue"
    case criticalValue = "AXCriticalValue"
}

public protocol TypedElementAttribute {
    associatedtype CastType
    var stringValue: String { get }
}

public struct RoleElementAttribute: TypedElementAttribute                       { public var stringValue: String { "AXRole" }; public typealias CastType = ElementRole }
public struct SubroleElementAttribute: TypedElementAttribute                    { public var stringValue: String { "AXSubrole" }; public typealias CastType = Element }
public struct RoleDescriptionElementAttribute: TypedElementAttribute            { public var stringValue: String { "AXRoleDescription" }; public typealias CastType = Element }
public struct TitleElementAttribute: TypedElementAttribute                      { public var stringValue: String { "AXTitle" }; public typealias CastType = Element }
public struct DescriptionElementAttribute: TypedElementAttribute                { public var stringValue: String { "AXDescription" }; public typealias CastType = Element }
public struct HelpElementAttribute: TypedElementAttribute                       { public var stringValue: String { "AXHelp" }; public typealias CastType = Element }
public struct ParentElementAttribute: TypedElementAttribute                     { public var stringValue: String { "AXParent" }; public typealias CastType = Element }
public struct ChildrenElementAttribute: TypedElementAttribute                   { public var stringValue: String { "AXChildren" }; public typealias CastType = Element }
public struct ChildrenInNavigationOrderElementAttribute: TypedElementAttribute  { public var stringValue: String { "AXChildrenInNavigationOrder" }; public typealias CastType = Element }
public struct SelectedChildrenElementAttribute: TypedElementAttribute           { public var stringValue: String { "AXSelectedChildren" }; public typealias CastType = Element }
public struct VisibleChildrenElementAttribute: TypedElementAttribute            { public var stringValue: String { "AXVisibleChildren" }; public typealias CastType = Element }
public struct WindowElementAttribute: TypedElementAttribute                     { public var stringValue: String { "AXWindow" }; public typealias CastType = Element }
public struct TopLevelUIElementElementAttribute: TypedElementAttribute          { public var stringValue: String { "AXTopLevelUIElement" }; public typealias CastType = Element }
public struct TitleUIElementElementAttribute: TypedElementAttribute             { public var stringValue: String { "AXTitleUIElement" }; public typealias CastType = Element }
public struct ServesAsTitleForUIElementElementAttribute: TypedElementAttribute  { public var stringValue: String { "AXServesAsTitleForUIElement" }; public typealias CastType = Element }
public struct LinkedUIElementsElementAttribute: TypedElementAttribute           { public var stringValue: String { "AXLinkedUIElements" }; public typealias CastType = Element }
public struct SharedFocusElementsElementAttribute: TypedElementAttribute        { public var stringValue: String { "AXSharedFocusElements" }; public typealias CastType = Element }
public struct FocusableAncestorElementAttribute: TypedElementAttribute          { public var stringValue: String { "AXFocusableAncestor" }; public typealias CastType = Element }
public struct EnabledElementAttribute: TypedElementAttribute                    { public var stringValue: String { "AXEnabled" }; public typealias CastType = Element }
public struct FocusedElementAttribute: TypedElementAttribute                    { public var stringValue: String { "AXFocused" }; public typealias CastType = Element }
public struct PositionElementAttribute: TypedElementAttribute                   { public var stringValue: String { "AXPosition" }; public typealias CastType = Element }
public struct SizeElementAttribute: TypedElementAttribute                       { public var stringValue: String { "AXSize" }; public typealias CastType = Element }
public struct FrameElementAttribute: TypedElementAttribute                      { public var stringValue: String { "AXFrame" }; public typealias CastType = Element }
public struct ValueElementAttribute: TypedElementAttribute                      { public var stringValue: String { "AXValue" }; public typealias CastType = Element }
public struct ValueDescriptionElementAttribute: TypedElementAttribute           { public var stringValue: String { "AXValueDescription" }; public typealias CastType = Element }
public struct MinValueElementAttribute: TypedElementAttribute                   { public var stringValue: String { "AXMinValue" }; public typealias CastType = Element }
public struct MaxValueElementAttribute: TypedElementAttribute                   { public var stringValue: String { "AXMaxValue" }; public typealias CastType = Element }
public struct ValueIncrementElementAttribute: TypedElementAttribute             { public var stringValue: String { "AXValueIncrement" }; public typealias CastType = Element }
public struct ValueWrapsElementAttribute: TypedElementAttribute                 { public var stringValue: String { "AXValueWraps" }; public typealias CastType = Element }
public struct AllowedValuesElementAttribute: TypedElementAttribute              { public var stringValue: String { "AXAllowedValues" }; public typealias CastType = Element }
public struct PlaceholderValueElementAttribute: TypedElementAttribute           { public var stringValue: String { "AXPlaceholderValue" }; public typealias CastType = Element }
public struct SelectedTextElementAttribute: TypedElementAttribute               { public var stringValue: String { "AXSelectedText" }; public typealias CastType = Element }
public struct SelectedTextRangeElementAttribute: TypedElementAttribute          { public var stringValue: String { "AXSelectedTextRange" }; public typealias CastType = Element }
public struct SelectedTextRangesElementAttribute: TypedElementAttribute         { public var stringValue: String { "AXSelectedTextRanges" }; public typealias CastType = Element }
public struct VisibleTextRangeElementAttribute: TypedElementAttribute           { public var stringValue: String { "AXVisibleTextRange" }; public typealias CastType = Element }
public struct NumberOfCharactersElementAttribute: TypedElementAttribute         { public var stringValue: String { "AXNumberOfCharacters" }; public typealias CastType = Element }
public struct SharedTextUIElementsElementAttribute: TypedElementAttribute       { public var stringValue: String { "AXSharedTextUIElements" }; public typealias CastType = Element }
public struct SharedCharacterRangeElementAttribute: TypedElementAttribute       { public var stringValue: String { "AXSharedCharacterRange" }; public typealias CastType = Element }
public struct InsertionPointLineNumberElementAttribute: TypedElementAttribute   { public var stringValue: String { "AXInsertionPointLineNumber" }; public typealias CastType = Element }
public struct MainElementAttribute: TypedElementAttribute                       { public var stringValue: String { "AXMain" }; public typealias CastType = Element }
public struct MinimizedElementAttribute: TypedElementAttribute                  { public var stringValue: String { "AXMinimized" }; public typealias CastType = Element }
public struct CloseButtonElementAttribute: TypedElementAttribute                { public var stringValue: String { "AXCloseButton" }; public typealias CastType = Element }
public struct ZoomButtonElementAttribute: TypedElementAttribute                 { public var stringValue: String { "AXZoomButton" }; public typealias CastType = Element }
public struct MinimizeButtonElementAttribute: TypedElementAttribute             { public var stringValue: String { "AXMinimizeButton" }; public typealias CastType = Element }
public struct ToolbarButtonElementAttribute: TypedElementAttribute              { public var stringValue: String { "AXToolbarButton" }; public typealias CastType = Element }
public struct FullScreenButtonElementAttribute: TypedElementAttribute           { public var stringValue: String { "AXFullScreenButton" }; public typealias CastType = Element }
public struct ProxyElementAttribute: TypedElementAttribute                      { public var stringValue: String { "AXProxy" }; public typealias CastType = Element }
public struct GrowAreaElementAttribute: TypedElementAttribute                   { public var stringValue: String { "AXGrowArea" }; public typealias CastType = Element }
public struct ModalElementAttribute: TypedElementAttribute                      { public var stringValue: String { "AXModal" }; public typealias CastType = Element }
public struct DefaultButtonElementAttribute: TypedElementAttribute              { public var stringValue: String { "AXDefaultButton" }; public typealias CastType = Element }
public struct CancelButtonElementAttribute: TypedElementAttribute               { public var stringValue: String { "AXCancelButton" }; public typealias CastType = Element }
public struct MenuItemCmdCharElementAttribute: TypedElementAttribute            { public var stringValue: String { "AXMenuItemCmdChar" }; public typealias CastType = Element }
public struct MenuItemCmdVirtualKeyElementAttribute: TypedElementAttribute      { public var stringValue: String { "AXMenuItemCmdVirtualKey" }; public typealias CastType = Element }
public struct MenuItemCmdGlyphElementAttribute: TypedElementAttribute           { public var stringValue: String { "AXMenuItemCmdGlyph" }; public typealias CastType = Element }
public struct MenuItemCmdModifiersElementAttribute: TypedElementAttribute       { public var stringValue: String { "AXMenuItemCmdModifiers" }; public typealias CastType = Element }
public struct MenuItemMarkCharElementAttribute: TypedElementAttribute           { public var stringValue: String { "AXMenuItemMarkChar" }; public typealias CastType = Element }
public struct MenuItemPrimaryUIElementElementAttribute: TypedElementAttribute   { public var stringValue: String { "AXMenuItemPrimaryUIElement" }; public typealias CastType = Element }
public struct MenuBarElementAttribute: TypedElementAttribute                    { public var stringValue: String { "AXMenuBar" }; public typealias CastType = Element }
public struct WindowsElementAttribute: TypedElementAttribute                    { public var stringValue: String { "AXWindows" }; public typealias CastType = Element }
public struct FrontmostElementAttribute: TypedElementAttribute                  { public var stringValue: String { "AXFrontmost" }; public typealias CastType = Element }
public struct HiddenElementAttribute: TypedElementAttribute                     { public var stringValue: String { "AXHidden" }; public typealias CastType = Element }
public struct MainWindowElementAttribute: TypedElementAttribute                 { public var stringValue: String { "AXMainWindow" }; public typealias CastType = Element }
public struct FocusedWindowElementAttribute: TypedElementAttribute              { public var stringValue: String { "AXFocusedWindow" }; public typealias CastType = Element }
public struct FocusedUIElementElementAttribute: TypedElementAttribute           { public var stringValue: String { "AXFocusedUIElement" }; public typealias CastType = Element }
public struct ExtrasMenuBarElementAttribute: TypedElementAttribute              { public var stringValue: String { "AXExtrasMenuBar" }; public typealias CastType = Element }
public struct RowsElementAttribute: TypedElementAttribute                       { public var stringValue: String { "AXRows" }; public typealias CastType = Element }
public struct VisibleRowsElementAttribute: TypedElementAttribute                { public var stringValue: String { "AXVisibleRows" }; public typealias CastType = Element }
public struct SelectedRowsElementAttribute: TypedElementAttribute               { public var stringValue: String { "AXSelectedRows" }; public typealias CastType = Element }
public struct ColumnsElementAttribute: TypedElementAttribute                    { public var stringValue: String { "AXColumns" }; public typealias CastType = Element }
public struct VisibleColumnsElementAttribute: TypedElementAttribute             { public var stringValue: String { "AXVisibleColumns" }; public typealias CastType = Element }
public struct SelectedColumnsElementAttribute: TypedElementAttribute            { public var stringValue: String { "AXSelectedColumns" }; public typealias CastType = Element }
public struct SelectedCellsElementAttribute: TypedElementAttribute              { public var stringValue: String { "AXSelectedCells" }; public typealias CastType = Element }
public struct SortDirectionElementAttribute: TypedElementAttribute              { public var stringValue: String { "AXSortDirection" }; public typealias CastType = Element }
public struct ColumnHeaderUIElementsElementAttribute: TypedElementAttribute     { public var stringValue: String { "AXColumnHeaderUIElements" }; public typealias CastType = Element }
public struct IndexElementAttribute: TypedElementAttribute                      { public var stringValue: String { "AXIndex" }; public typealias CastType = Element }
public struct DisclosingElementAttribute: TypedElementAttribute                 { public var stringValue: String { "AXDisclosing" }; public typealias CastType = Element }
public struct DisclosedRowsElementAttribute: TypedElementAttribute              { public var stringValue: String { "AXDisclosedRows" }; public typealias CastType = Element }
public struct DisclosedByRowElementAttribute: TypedElementAttribute             { public var stringValue: String { "AXDisclosedByRow" }; public typealias CastType = Element }
public struct HorizontalScrollBarElementAttribute: TypedElementAttribute        { public var stringValue: String { "AXHorizontalScrollBar" }; public typealias CastType = Element }
public struct VerticalScrollBarElementAttribute: TypedElementAttribute          { public var stringValue: String { "AXVerticalScrollBar" }; public typealias CastType = Element }
public struct OrientationElementAttribute: TypedElementAttribute                { public var stringValue: String { "AXOrientation" }; public typealias CastType = Element }
public struct HeaderElementAttribute: TypedElementAttribute                     { public var stringValue: String { "AXHeader" }; public typealias CastType = Element }
public struct EditedElementAttribute: TypedElementAttribute                     { public var stringValue: String { "AXEdited" }; public typealias CastType = Element }
public struct TabsElementAttribute: TypedElementAttribute                       { public var stringValue: String { "AXTabs" }; public typealias CastType = Element }
public struct OverflowButtonElementAttribute: TypedElementAttribute             { public var stringValue: String { "AXOverflowButton" }; public typealias CastType = Element }
public struct FilenameAttributeElementAttribute: TypedElementAttribute          { public var stringValue: String { "AXFilenameAttribute" }; public typealias CastType = Element }
public struct ExpandedElementAttribute: TypedElementAttribute                   { public var stringValue: String { "AXExpanded" }; public typealias CastType = Element }
public struct SelectedElementAttribute: TypedElementAttribute                   { public var stringValue: String { "AXSelected" }; public typealias CastType = Element }
public struct SplittersElementAttribute: TypedElementAttribute                  { public var stringValue: String { "AXSplitters" }; public typealias CastType = Element }
public struct ContentsElementAttribute: TypedElementAttribute                   { public var stringValue: String { "AXContents" }; public typealias CastType = Element }
public struct NextContentsElementAttribute: TypedElementAttribute               { public var stringValue: String { "AXNextContents" }; public typealias CastType = Element }
public struct PreviousContentsElementAttribute: TypedElementAttribute           { public var stringValue: String { "AXPreviousContents" }; public typealias CastType = Element }
public struct DocumentElementAttribute: TypedElementAttribute                   { public var stringValue: String { "AXDocument" }; public typealias CastType = Element }
public struct IncrementerElementAttribute: TypedElementAttribute                { public var stringValue: String { "AXIncrementer" }; public typealias CastType = Element }
public struct DecrementButtonElementAttribute: TypedElementAttribute            { public var stringValue: String { "AXDecrementButton" }; public typealias CastType = Element }
public struct IncrementButtonElementAttribute: TypedElementAttribute            { public var stringValue: String { "AXIncrementButton" }; public typealias CastType = Element }
public struct ColumnTitleElementAttribute: TypedElementAttribute                { public var stringValue: String { "AXColumnTitle" }; public typealias CastType = Element }
public struct URLElementAttribute: TypedElementAttribute                        { public var stringValue: String { "AXURL" }; public typealias CastType = Element }
public struct LabelValueElementAttribute: TypedElementAttribute                 { public var stringValue: String { "AXLabelValue" }; public typealias CastType = Element }
public struct ShownMenuUIElementElementAttribute: TypedElementAttribute         { public var stringValue: String { "AXShownMenuUIElement" }; public typealias CastType = Element }
public struct FocusedApplicationElementAttribute: TypedElementAttribute         { public var stringValue: String { "AXFocusedApplication" }; public typealias CastType = Element }
public struct ElementBusyElementAttribute: TypedElementAttribute                { public var stringValue: String { "AXElementBusy" }; public typealias CastType = Element }
public struct AlternateUIVisibleElementAttribute: TypedElementAttribute         { public var stringValue: String { "AXAlternateUIVisible" }; public typealias CastType = Element }
public struct IsApplicationRunningElementAttribute: TypedElementAttribute       { public var stringValue: String { "AXIsApplicationRunning" }; public typealias CastType = Element }
public struct SearchButtonElementAttribute: TypedElementAttribute               { public var stringValue: String { "AXSearchButton" }; public typealias CastType = Element }
public struct ClearButtonElementAttribute: TypedElementAttribute                { public var stringValue: String { "AXClearButton" }; public typealias CastType = Element }
public struct WarningValueElementAttribute: TypedElementAttribute               { public var stringValue: String { "AXWarningValue" }; public typealias CastType = Element }
public struct CriticalValueElementAttribute: TypedElementAttribute              { public var stringValue: String { "AXCriticalValue" }; public typealias CastType = Element }
