//
//  Element+Attributes.swift
//  DeskFigureKit
//
//  Created by Kai Quan Tay on 14/12/26.
//

@preconcurrency import ApplicationServices

extension Element {
    /// Retrieves the set of attributes supported by this element.
    /// - Returns: Set of attributes.
    public func getAttributeSet() throws -> Set<ElementAttribute> {
        let attributes = try listAttributes()
        return Set(attributes.lazy.compactMap({ElementAttribute(rawValue: $0)}))
    }

    /// Reads the value associated with a given attribute of this element.
    /// - Parameter attribute: Attribute whose value is to be read.
    /// - Returns: Value of the attribute, if any.
    public func getAttribute(_ attribute: ElementAttribute) throws -> Sendable? {
        let output = try getAttribute(attribute.rawValue)
        if attribute == .role, let output = output as? String {
            return ElementRole(rawValue: output)
        }
        if attribute == .subrole, let output = output as? String {
            return ElementSubrole(rawValue: output)
        }
        return output
    }

    /// Writes a value to the specified attribute of this element.
    /// - Parameters:
    ///   - attribute: Attribute to be written.
    ///   - value: Value to write.
    public func setAttribute(_ attribute: ElementAttribute, value: Sendable) throws {
        return try setAttribute(attribute.rawValue, value: value)
    }

    /// Retrieves the set of parameterized attributes supported by this element.
    /// - Returns: Set of parameterized attributes.
    public func getParameterizedAttributeSet() throws -> Set<ElementParameterizedAttribute> {
        let attributes = try listParameterizedAttributes()
        return Set(attributes.lazy.compactMap({ElementParameterizedAttribute(rawValue: $0)}))
    }

    /// Queries the specified parameterized attribute of this element.
    /// - Parameters:
    ///   - attribute: Parameterized attribute to query.
    ///   - input: Input value.
    /// - Returns: Output value.
    public func queryParameterizedAttribute(_ attribute: ElementParameterizedAttribute, input: Sendable) throws -> Sendable? {
        return try queryParameterizedAttribute(attribute.rawValue, input: input)
    }

    /// Creates a list of all the known attributes of this element.
    /// - Returns: List of attributes.
    internal func listAttributes() throws -> [String] {
        var attributes: CFArray?
        let result = AXUIElementCopyAttributeNames(element, &attributes)
        let error = ElementError(from: result)
        switch error {
        case .success:
            break
        case .apiDisabled, .invalidElement, .notImplemented, .timeout:
            throw error
        default:
            fatalError("Unexpected error reading an accessibility element's attribute names: \(error)")
        }
        guard let attributes = [Sendable?](legacyValue: attributes as CFTypeRef) else {
            return []
        }
        return attributes.compactMap({$0 as? String})
    }

    /// Reads the value associated with a given attribute of this element.
    /// - Parameter attribute: Attribute whose value is to be read.
    /// - Returns: Value of the attribute, if any.
    internal func getAttribute(_ attribute: String) throws -> Sendable? {
        var value: CFTypeRef?
        let result = AXUIElementCopyAttributeValue(element, attribute as CFString, &value)
        let error = ElementError(from: result)
        switch error {
        case .success:
            break
        case .attributeUnsupported, .noValue, .systemFailure, .illegalArgument:
            return nil
        case .apiDisabled, .invalidElement, .notImplemented, .timeout:
            throw error
        default:
            fatalError("Unexpected error getting value for accessibility element attribute \(attribute): \(error)")
        }
        guard let value = value else {
            return nil
        }
        return fromLegacy(value: value)
    }

    /// Writes a value to the specified attribute of this element.
    /// - Parameters:
    ///   - attribute: Attribute to be written.
    ///   - value: Value to write.
    internal func setAttribute(_ attribute: String, value: Sendable) throws {
        guard let value = value as? any ElementLegacy else {
            throw ElementError.illegalArgument
        }
        let result = AXUIElementSetAttributeValue(element, attribute as CFString, value as CFTypeRef)
        let error = ElementError(from: result)
        switch error {
        case .success, .systemFailure, .attributeUnsupported, .illegalArgument:
            break
        case .apiDisabled, .invalidElement, .notEnoughPrecision, .notImplemented, .timeout:
            throw error
        default:
            fatalError("Unexpected error setting accessibility element attribute \(attribute): \(error)")
        }
    }

    /// Lists the parameterized attributes available to this element.
    /// - Returns: List of parameterized attributes.
    internal func listParameterizedAttributes() throws -> [String] {
        var parameterizedAttributes: CFArray?
        let result = AXUIElementCopyParameterizedAttributeNames(element, &parameterizedAttributes)
        let error = ElementError(from: result)
        switch error {
        case .success:
            break
        case .apiDisabled, .invalidElement, .notImplemented, .timeout:
            throw error
        default:
            fatalError("Unexpected error reading an accessibility element's parameterized attribute names: \(error)")
        }
        guard let parameterizedAttributes = [Sendable?](legacyValue: parameterizedAttributes as CFTypeRef) else {
            return []
        }
        return parameterizedAttributes.compactMap({$0 as? String})
    }

    /// Queries the specified parameterized attribute of this element.
    /// - Parameters:
    ///   - attribute: Parameterized attribute to query.
    ///   - input: Input value.
    /// - Returns: Output value.
    internal func queryParameterizedAttribute(_ attribute: String, input: Sendable) throws -> Sendable? {
        guard let input = input as? any ElementLegacy else {
            throw ElementError.illegalArgument
        }
        var output: CFTypeRef?
        let result = AXUIElementCopyParameterizedAttributeValue(element, attribute as CFString, input.legacyValue as CFTypeRef, &output)
        let error = ElementError(from: result)
        switch error {
        case .success:
            break
        case .noValue, .parameterizedAttributeUnsupported, .systemFailure, .illegalArgument:
            return nil
        case .apiDisabled, .invalidElement, .notEnoughPrecision, .notImplemented, .timeout:
            throw error
        default:
            fatalError("Unrecognized error querying parameterized accessibility element attribute \(attribute): \(error)")
        }
        return fromLegacy(value: output)
    }
}
