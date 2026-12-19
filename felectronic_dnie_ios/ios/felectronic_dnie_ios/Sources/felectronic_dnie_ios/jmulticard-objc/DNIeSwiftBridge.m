#import "DNIeSwiftBridge.h"

@implementation DNIeSwiftBridge

+ (nullable JavaSecurityCertX509Certificate *)
    certificateFromDnie:(EsGobJmulticardCardDnieDnie *)dnie
                  alias:(NSString *)alias {
  return [dnie getCertificateWithNSString:alias];
}

+ (nullable id<EsGobJmulticardCardPrivateKeyReference>)
    privateKeyFromDnie:(EsGobJmulticardCardDnieDnie *)dnie
                 alias:(NSString *)alias {
  return [dnie getPrivateKeyWithNSString:alias];
}

@end
