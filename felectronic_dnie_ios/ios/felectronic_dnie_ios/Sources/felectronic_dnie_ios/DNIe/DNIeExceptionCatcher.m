#import "DNIeExceptionCatcher.h"

#import "es/gob/jmulticard/card/BadPinException.h"
#import "java/lang/Throwable.h"

NSString *const DNIeExceptionCausesKey = @"causes";
NSString *const DNIeExceptionRetriesKey = @"retries";

@implementation DNIeExceptionCatcher

+ (BOOL)tryBlock:(void(NS_NOESCAPE ^)(void))tryBlock
           error:(NSError *_Nullable *_Nullable)error {
  @try {
    tryBlock();
    return YES;
  } @catch (NSException *exception) {
    if (error) {
      *error = [NSError errorWithDomain:exception.name
                                   code:0
                               userInfo:[self userInfoFor:exception]];
    }
    return NO;
  }
}

+ (NSDictionary *)userInfoFor:(NSException *)exception {
  NSMutableDictionary *userInfo = [NSMutableDictionary dictionary];
  if (exception.reason) {
    userInfo[NSLocalizedDescriptionKey] = exception.reason;
  }
  NSMutableArray<NSString *> *causes = [NSMutableArray array];
  id cause = exception;
  while (cause != nil && causes.count < 8) {
    [causes addObject:NSStringFromClass([cause class])];
    if ([cause isKindOfClass:[EsGobJmulticardCardBadPinException class]]) {
      userInfo[DNIeExceptionRetriesKey] = @([cause getRemainingRetries]);
    }
    cause = [cause isKindOfClass:[JavaLangThrowable class]] ? [cause getCause] : nil;
  }
  userInfo[DNIeExceptionCausesKey] = causes;
  return userInfo;
}

@end
