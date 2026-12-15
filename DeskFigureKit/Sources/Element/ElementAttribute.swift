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

import Foundation

extension Element {
    func getAttrRole()                      throws -> ElementRole?              { try getAttribute(.role) as? ElementRole }
    func getAttrSubrole()                   throws -> ElementSubrole?           { try getAttribute(.subrole) as? ElementSubrole }
    func getAttrRoleDescription()           throws -> String?                   { try getAttribute(.roleDescription) as? String }
    func getAttrTitle()                     throws -> String?                   { try getAttribute(.title) as? String }
    func getAttrDescription()               throws -> String?                   { try getAttribute(.description) as? String }
    func getAttrHelp()                      throws -> String?                   { try getAttribute(.help) as? String }
    func getAttrParent()                    throws -> Element?                  { try getAttribute(.parentElement) as? Element }
    func getAttrChildren()                  throws -> [Element]?                { try getAttribute(.childElements) as? [Element] }
    func getAttrChildrenInNavigationOrder() throws -> [Element]?                { try getAttribute(.childElementsInNavigationOrder) as? [Element] }
    func getAttrSelectedChildren()          throws -> [Element]?                { try getAttribute(.selectedChildrenElements) as? [Element] }
    func getAttrVisibleChildren()           throws -> [Element]?                { try getAttribute(.visibleChildrenElements) as? [Element] }
    func getAttrWindow()                    throws -> Element?                  { try getAttribute(.windowElement) as? Element }
    func getAttrTopLevelUIElement()         throws -> Element?                  { try getAttribute(.topLevelElement) as? Element }
    func getAttrTitleUIElement()            throws -> Element?                  { try getAttribute(.titleElement) as? Element }
    func getAttrServesAsTitleForUIElement() throws -> Bool?                     { try getAttribute(.servesAsTitleForElement) as? Bool }
    func getAttrLinkedUIElements()          throws -> [Element]?                { try getAttribute(.linkedElements) as? [Element] }
    func getAttrSharedFocusElements()       throws -> [Element]?                { try getAttribute(.sharedFocusElements) as? [Element] }
    func getAttrFocusableAncestor()         throws -> Element?                  { try getAttribute(.focusableAncestor) as? Element }
    func getAttrEnabled()                   throws -> Bool?                     { try getAttribute(.isEnabled) as? Bool }
    func getAttrFocused()                   throws -> Bool?                     { try getAttribute(.isFocused) as? Bool }
    func getAttrPosition()                  throws -> CGPoint?                  { try getAttribute(.position) as? CGPoint }
    func getAttrSize()                      throws -> CGSize?                   { try getAttribute(.size) as? CGSize }
    func getAttrFrame()                     throws -> CGRect?                   { try getAttribute(.frame) as? CGRect }
    func getAttrValue()                     throws -> UInt32?                   { try getAttribute(.value) as? UInt32 }
    func getAttrValueDescription()          throws -> String?                   { try getAttribute(.valueDescription) as? String }
    func getAttrMinValue()                  throws -> CGFloat?                  { try getAttribute(.minValue) as? CGFloat }
    func getAttrMaxValue()                  throws -> CGFloat?                  { try getAttribute(.maxValue) as? CGFloat }
    func getAttrValueIncrement()            throws -> CGFloat?                  { try getAttribute(.valueIncrement) as? CGFloat }
    func getAttrValueWraps()                throws -> Bool?                     { try getAttribute(.valueWraps) as? Bool }
    func getAttrAllowedValues()             throws -> [CGFloat]?                { try getAttribute(.allowedValues) as? [CGFloat] }
    func getAttrPlaceholderValue()          throws -> CGFloat?                  { try getAttribute(.placeholderValue) as? CGFloat }
    func getAttrSelectedText()              throws -> String?                   { try getAttribute(.selectedText) as? String }
    func getAttrSelectedTextRange()         throws -> Range<String.Index>?      { try getAttribute(.selectedTextRange) as? Range<String.Index> }
    func getAttrSelectedTextRanges()        throws -> RangeSet<String.Index>?   { try getAttribute(.selectedTextRanges) as? RangeSet<String.Index> }
    func getAttrVisibleTextRange()          throws -> Range<String.Index>?      { try getAttribute(.visibleTextRange) as? Range<String.Index> }
    func getAttrNumberOfCharacters()        throws -> Int?                      { try getAttribute(.numberOfCharacters) as? Int }
    func getAttrSharedTextUIElements()      throws -> [Element]?                { try getAttribute(.sharedTextElements) as? [Element] }
    func getAttrSharedCharacterRange()      throws -> Range<String.Index>?      { try getAttribute(.sharedCharacteRange) as? Range<String.Index> }
    func getAttrInsertionPointLineNumber()  throws -> Int?                      { try getAttribute(.insertionPointLineNumber) as? Int }
    func getAttrMain()                      throws -> Bool?                     { try getAttribute(.isMain) as? Bool }
    func getAttrMinimized()                 throws -> Bool?                     { try getAttribute(.isMinimized) as? Bool }
    func getAttrCloseButton()               throws -> Element?                  { try getAttribute(.closeButton) as? Element }
    func getAttrZoomButton()                throws -> Element?                  { try getAttribute(.zoomButton) as? Element }
    func getAttrMinimizeButton()            throws -> Element?                  { try getAttribute(.minimizeButton) as? Element }
    func getAttrToolbarButton()             throws -> Element?                  { try getAttribute(.toolbar) as? Element }
    func getAttrFullScreenButton()          throws -> Element?                  { try getAttribute(.fullScreenButton) as? Element }
    func getAttrProxy()                     throws -> Element?                  { try getAttribute(.proxy) as? Element }
    func getAttrGrowArea()                  throws -> Element?                  { try getAttribute(.growArea) as? Element }
    func getAttrModal()                     throws -> Bool?                     { try getAttribute(.isModal) as? Bool }
    func getAttrDefaultButton()             throws -> Element?                  { try getAttribute(.defaultButton) as? Element }
    func getAttrCancelButton()              throws -> Element?                  { try getAttribute(.cancelButton) as? Element }
    func getAttrMenuItemCmdChar()           throws -> Bool?                     { try getAttribute(.menuItemCmdChar) as? Bool }
    func getAttrMenuItemCmdVirtualKey()     throws -> Bool?                     { try getAttribute(.menuItemCmdVirtualKey) as? Bool }
    func getAttrMenuItemCmdGlyph()          throws -> Bool?                     { try getAttribute(.menuItemCmdGlyph) as? Bool }
    func getAttrMenuItemCmdModifiers()      throws -> Bool?                     { try getAttribute(.menuItemCmdModifiers) as? Bool }
    func getAttrMenuItemMarkChar()          throws -> Bool?                     { try getAttribute(.menuItemMarkChar) as? Bool }
    func getAttrMenuItemPrimaryUIElement()  throws -> Element?                  { try getAttribute(.menuItemPrimaryElement) as? Element }
    func getAttrMenuBar()                   throws -> Element?                  { try getAttribute(.menuBar) as? Element }
    func getAttrWindows()                   throws -> [Element]?                { try getAttribute(.windows) as? [Element] }
    func getAttrFrontmost()                 throws -> Element?                  { try getAttribute(.frontmostWindow) as? Element }
    func getAttrHidden()                    throws -> Bool?                     { try getAttribute(.hidden) as? Bool }
    func getAttrMainWindow()                throws -> Element?                  { try getAttribute(.mainWindow) as? Element }
    func getAttrFocusedWindow()             throws -> Element?                  { try getAttribute(.focusedWindow) as? Element }
    func getAttrFocusedUIElement()          throws -> Element?                  { try getAttribute(.focusedElement) as? Element }
    func getAttrExtrasMenuBar()             throws -> Element?                  { try getAttribute(.extrasMenuBar) as? Element }
    func getAttrRows()                      throws -> [Element]?                { try getAttribute(.rows) as? [Element] }
    func getAttrVisibleRows()               throws -> [Element]?                { try getAttribute(.visibleRows) as? [Element] }
    func getAttrSelectedRows()              throws -> [Element]?                { try getAttribute(.selectedRows) as? [Element] }
    func getAttrColumns()                   throws -> [Element]?                { try getAttribute(.columns) as? [Element] }
    func getAttrVisibleColumns()            throws -> [Element]?                { try getAttribute(.visibleColumns) as? [Element] }
    func getAttrSelectedColumns()           throws -> [Element]?                { try getAttribute(.selectedColumns) as? [Element] }
    func getAttrSelectedCells()             throws -> [Element]?                { try getAttribute(.selectedCells) as? [Element] }
    func getAttrSortDirection()             throws -> Int?                      { try getAttribute(.sortDirection) as? Int }
    func getAttrColumnHeaderUIElements()    throws -> [Element]?                { try getAttribute(.columnHeaderElements) as? [Element] }
    func getAttrIndex()                     throws -> Int?                      { try getAttribute(.index) as? Int }
    func getAttrDisclosing()                throws -> Bool?                     { try getAttribute(.disclosing) as? Bool }
    func getAttrDisclosedRows()             throws -> [Element]?                { try getAttribute(.disclosedRows) as? [Element] }
    func getAttrDisclosedByRow()            throws -> [Element]?                { try getAttribute(.disclosedByRow) as? [Element] }
    func getAttrHorizontalScrollBar()       throws -> Element?                  { try getAttribute(.horizontalScrollBar) as? Element }
    func getAttrVerticalScrollBar()         throws -> Element?                  { try getAttribute(.verticalScrollBar) as? Element }
    func getAttrOrientation()               throws -> String?                   { try getAttribute(.orientation) as? String }
    func getAttrHeader()                    throws -> Element?                  { try getAttribute(.header) as? Element }
    func getAttrEdited()                    throws -> Bool?                     { try getAttribute(.edited) as? Bool }
    func getAttrTabs()                      throws -> [Element]?                { try getAttribute(.tabs) as? [Element] }
    func getAttrOverflowButton()            throws -> Element?                  { try getAttribute(.overflowButton) as? Element }
    func getAttrFilenameAttribute()         throws -> String?                   { try getAttribute(.fileName) as? String }
    func getAttrExpanded()                  throws -> Element?                  { try getAttribute(.expanded) as? Element }
    func getAttrSelected()                  throws -> Bool?                     { try getAttribute(.selected) as? Bool }
    func getAttrSplitters()                 throws -> [Element]?                { try getAttribute(.splitters) as? [Element] }
    func getAttrContents()                  throws -> Element?                  { try getAttribute(.contents) as? Element }
    func getAttrNextContents()              throws -> Element?                  { try getAttribute(.nextContents) as? Element }
    func getAttrPreviousContents()          throws -> Element?                  { try getAttribute(.previousContents) as? Element }
    func getAttrDocument()                  throws -> Element?                  { try getAttribute(.document) as? Element }
    func getAttrIncrementer()               throws -> Element?                  { try getAttribute(.incrementer) as? Element }
    func getAttrDecrementButton()           throws -> Element?                  { try getAttribute(.decrementButton) as? Element }
    func getAttrIncrementButton()           throws -> Element?                  { try getAttribute(.incrementButton) as? Element }
    func getAttrColumnTitle()               throws -> String?                   { try getAttribute(.columnTitle) as? String }
    func getAttrURL()                       throws -> URL?                      { try getAttribute(.url) as? URL }
    func getAttrLabelValue()                throws -> String?                   { try getAttribute(.labelValue) as? String }
    func getAttrShownMenuUIElement()        throws -> Element?                  { try getAttribute(.shownMenuElement) as? Element }
    func getAttrFocusedApplication()        throws -> Element?                  { try getAttribute(.focusedApplication) as? Element }
    func getAttrElementBusy()               throws -> Bool?                     { try getAttribute(.elementBusy) as? Bool }
    func getAttrAlternateUIVisible()        throws -> Bool?                     { try getAttribute(.alternateUIVisible) as? Bool }
    func getAttrIsApplicationRunning()      throws -> Bool?                     { try getAttribute(.isApplicationRunning) as? Bool }
    func getAttrSearchButton()              throws -> Element?                  { try getAttribute(.searchButton) as? Element }
    func getAttrClearButton()               throws -> Element?                  { try getAttribute(.clearButton) as? Element }
    func getAttrWarningValue()              throws -> String?                   { try getAttribute(.warningValue) as? String }
    func getAttrCriticalValue()             throws -> CGFloat?                  { try getAttribute(.criticalValue) as? CGFloat }
}
