import Foundation

/// The exception jmulticard would throw, made by name as j2objc names it.
///
/// Finding it at all also shows that the transpiled code is in the app.
func javaException(_ name: String, _ code: Int32? = nil) -> NSException {
    guard let type = NSClassFromString(name) as? NSObject.Type else {
        fatalError("\(name) is not linked")
    }
    guard let code else { return unsafeDowncast(type.init(), to: NSException.self) }
    typealias Make = @convention(c) (AnyObject, Selector, Int32) -> Unmanaged<NSException>
    let selector = NSSelectorFromString("initWithInt:")
    let allocated = class_createInstance(type, 0) as AnyObject
    let make = unsafeBitCast(type.instanceMethod(for: selector), to: Make.self)
    return make(allocated, selector, code).takeUnretainedValue()
}
