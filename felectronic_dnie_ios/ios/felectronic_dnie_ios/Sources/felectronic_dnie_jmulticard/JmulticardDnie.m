#import "JmulticardDnie.h"

#import "CustomApduConnection.h"
#import "CustomDnieCallbackHandler.h"
#import "IOSPrimitiveArray.h"
#import "es/gob/jmulticard/card/PrivateKeyReference.h"
#import "es/gob/jmulticard/card/dnie/Dnie.h"
#import "es/gob/jmulticard/card/dnie/DnieFactory.h"
#import "es/gob/jmulticard/card/dnie/DnieNfc.h"
#import "es/gob/jmulticard/crypto/BcCryptoHelper.h"
#import "java/security/cert/X509Certificate.h"

@interface JmulticardDnie ()

@property (nonatomic, retain) EsGobJmulticardCardDnieDnie *dnie;

- (instancetype)initWithDnie:(EsGobJmulticardCardDnieDnie *)dnie;

@end

@implementation JmulticardDnie

+ (NSString *)authenticationAlias {
  return EsGobJmulticardCardDnieDnie.CERT_ALIAS_AUTH;
}

+ (NSString *)signatureAlias {
  return EsGobJmulticardCardDnieDnie.CERT_ALIAS_SIGN;
}

+ (instancetype)openWithCan:(NSString *)can
                        pin:(NSString *)pin
                transceiver:(JmulticardTransceiver)transceiver {
  CustomApduConnection *connection =
      [[[CustomApduConnection alloc] initWithTransceiver:transceiver] autorelease];
  EsGobJmulticardCryptoBcCryptoHelper *crypto =
      [[[EsGobJmulticardCryptoBcCryptoHelper alloc] init] autorelease];
  CustomDnieCallbackHandler *secrets =
      [[[CustomDnieCallbackHandler alloc] initWithNSString:can withNSString:pin] autorelease];
  EsGobJmulticardCardDnieDnie *dnie = [EsGobJmulticardCardDnieDnieFactory
      getDnieNfcWithEsGobJmulticardConnectionApduConnection:connection
                                withEsGobJmulticardCryptoHelper:crypto
              withJavaxSecurityAuthCallbackCallbackHandler:secrets];
  return dnie == nil ? nil : [[[self alloc] initWithDnie:dnie] autorelease];
}

- (instancetype)initWithDnie:(EsGobJmulticardCardDnieDnie *)dnie {
  self = [super init];
  if (self) {
    _dnie = [dnie retain];
  }
  return self;
}

- (NSData *)certificateWithAlias:(NSString *)alias {
  return [[[self.dnie getCertificateWithNSString:alias] getEncoded] toNSData];
}

- (NSData *)sign:(NSData *)data algorithm:(NSString *)algorithm alias:(NSString *)alias {
  id<EsGobJmulticardCardPrivateKeyReference> key = [self.dnie getPrivateKeyWithNSString:alias];
  if (key == nil) {
    return nil;
  }
  return [[self.dnie signWithByteArray:[IOSByteArray arrayWithNSData:data]
                                 withNSString:algorithm
      withEsGobJmulticardCardPrivateKeyReference:key] toNSData];
}

- (void)openSecureChannel {
  [self.dnie openSecureChannelIfNotAlreadyOpened];
}

- (void)dealloc {
  [_dnie release];
  [super dealloc];
}

@end
