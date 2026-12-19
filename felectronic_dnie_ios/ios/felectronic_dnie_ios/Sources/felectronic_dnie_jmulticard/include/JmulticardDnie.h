#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// Sends a command to the card and blocks for its answer, status word
/// included. Answers `nil` if the card is gone.
typedef NSData *_Nullable (^JmulticardTransceiver)(NSData *command);

/// A DNIe opened with jmulticard, the Java library that speaks its protocol.
///
/// Swift sees jmulticard through this class alone, so none of the headers
/// j2objc generated have to be visible outside this target.
///
/// Every method blocks, and throws what jmulticard throws as an
/// `NSException`: call them inside `DNIeExceptionCatcher`.
@interface JmulticardDnie : NSObject

/// The certificate that proves who the holder is.
@property (class, readonly, copy) NSString *authenticationAlias;

/// The certificate that signs documents.
@property (class, readonly, copy) NSString *signatureAlias;

/// Opens the NFC channel of the card with its CAN.
///
/// The PIN is kept for later, and not sent until something needs it.
+ (nullable instancetype)openWithCan:(NSString *)can
                                 pin:(NSString *)pin
                         transceiver:(JmulticardTransceiver)transceiver;

- (instancetype)init NS_UNAVAILABLE;

/// The certificate as DER, or `nil` if the card does not have it.
- (nullable NSData *)certificateWithAlias:(NSString *)alias;

/// Signs `data` with `algorithm`, or answers `nil` if the card has no such key.
- (nullable NSData *)sign:(NSData *)data
                algorithm:(NSString *)algorithm
                    alias:(NSString *)alias;

/// Presents the PIN. A wrong one uses up an attempt.
- (void)openSecureChannel;

@end

NS_ASSUME_NONNULL_END
