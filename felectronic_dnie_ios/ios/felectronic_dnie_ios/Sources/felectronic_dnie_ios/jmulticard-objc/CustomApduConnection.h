//
//  CustomApduConnection.h
//
//  Created by Arturo Carretero Calvo on 3/1/23.
//  Copyright © 2023. All rights reserved.
//

#include "J2ObjC_header.h"

#pragma push_macro("INCLUDE_ALL_CustomApduConnection")
#ifdef RESTRICT_CustomApduConnection
#define INCLUDE_ALL_CustomApduConnection 0
#else
#define INCLUDE_ALL_CustomApduConnection 1
#endif
#undef RESTRICT_CustomApduConnection

#if __has_feature(nullability)
#pragma clang diagnostic push
#pragma GCC diagnostic ignored "-Wnullability"
#pragma GCC diagnostic ignored "-Wnullability-completeness"
#endif

#if !defined (CustomApduConnection_) && (INCLUDE_ALL_CustomApduConnection || defined(INCLUDE_CustomApduConnection))
#define CustomApduConnection_

#define RESTRICT_EsGobJmulticardApduConnectionAbstractApduConnectionIso7816 1
#define INCLUDE_EsGobJmulticardApduConnectionAbstractApduConnectionIso7816 1
#include "es/gob/jmulticard/connection/AbstractApduConnectionIso7816.h"

@class EsGobJmulticardConnectionApduConnectionProtocol;
@class EsGobJmulticardApduResponseApdu;
@class IOSByteArray;
@class IOSLongArray;
@protocol EsGobJmulticardConnectionApduConnection;
@protocol EsGobJmulticardConnectionCardConnectionListener;

/// Sends a command to the card and blocks for its answer, status word
/// included. Answers `nil` if the card is gone.
typedef NSData *_Nullable (^DNIeTransceiver)(NSData *_Nonnull command);

/// The connection jmulticard talks to the card through.
@interface CustomApduConnection : EsGobJmulticardConnectionAbstractApduConnectionIso7816

#pragma mark Public

- (instancetype __nonnull)initWithTransceiver:(DNIeTransceiver _Nonnull)transceiver;

- (void)addCardConnectionListenerWithEsGobJmulticardConnectionCardConnectionListener:(id<EsGobJmulticardConnectionCardConnectionListener>)ccl;

- (void)close;

- (jint)getMaxApduSize;

- (id<EsGobJmulticardConnectionApduConnection>)getSubConnection;

- (NSString *)getTerminalInfoWithInt:(jint)terminal;

- (IOSLongArray *)getTerminalsWithBoolean:(jboolean)onlyWithCardPresent;

- (jboolean)isOpen;

- (void)open;

- (void)removeCardConnectionListenerWithEsGobJmulticardConnectionCardConnectionListener:(id<EsGobJmulticardConnectionCardConnectionListener>)ccl;

- (IOSByteArray *)reset;

- (void)setProtocolWithEsGobJmulticardConnectionApduConnectionProtocol:(EsGobJmulticardConnectionApduConnectionProtocol *)p;

- (void)setTerminalWithInt:(jint)t;

#pragma mark Protected

- (EsGobJmulticardApduResponseApdu *)internalTransmitWithByteArray:(IOSByteArray *)apdu;

@end

#endif

#if __has_feature(nullability)
#pragma clang diagnostic pop
#endif
#pragma pop_macro("INCLUDE_ALL_CustomApduConnection")
