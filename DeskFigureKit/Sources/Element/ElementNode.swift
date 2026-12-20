//
//  ActionableElement.swift
//  
//
//  Created by Kai Quan Tay on 7/12/26.
//

import Foundation

/// A node in a tree representing a minimal representation of an AXElement, that being the description, frame, action, and children.
//@ElementActor
public struct ElementNode: Sendable {
    @ElementActor
    /// The original ``Element``
    public var element: Element
    /// The frame of this element
    public var frame: CGRect?
    /// The actions that the element supports
    public var actions: [String]
    /// The children of this element
    public var children: [ElementNode]
}
