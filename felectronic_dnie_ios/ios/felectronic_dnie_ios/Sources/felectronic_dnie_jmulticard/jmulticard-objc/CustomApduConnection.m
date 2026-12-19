//
//  CustomApduConnection.m
//
//  Created by Arturo Carretero Calvo on 3/1/23.
//  Copyright © 2023. All rights reserved.
//

#import "CustomApduConnection.h"

#include "IOSPrimitiveArray.h"
#include "J2ObjC_source.h"
#include "es/gob/jmulticard/apdu/ResponseApdu.h"
#include "es/gob/jmulticard/connection/AbstractApduConnectionIso7816.h"
#include "es/gob/jmulticard/connection/ApduConnection.h"
#include "es/gob/jmulticard/connection/ApduConnectionException.h"
#include "es/gob/jmulticard/connection/ApduConnectionProtocol.h"

#if __has_feature(objc_arc)
#error "es/gob/jmulticard/apdu/connection/CustomApduConnection must not be compiled with ARC (-fobjc-arc)"
#endif

@interface CustomApduConnection ()

@property (nonatomic, copy) JmulticardTransceiver transceiver;

@end

@implementation CustomApduConnection

- (instancetype)initWithTransceiver:(JmulticardTransceiver)transceiver {
  EsGobJmulticardConnectionAbstractApduConnectionIso7816_init(self);
  self.transceiver = transceiver;
  return self;
}

- (void)close {
}

- (IOSByteArray *)reset {
  IOSByteArray *atr = [IOSByteArray arrayWithBytes: (jbyte[]) {
    (jbyte) (jint) 0x3B,
    (jbyte) (jint) 0x88,
    (jbyte) (jint) 0x80,
    (jbyte) (jint) 0x01,
    (jbyte) (jint) 0xE1,
    (jbyte) (jint) 0xF3,
    (jbyte) (jint) 0x5E,
    (jbyte) (jint) 0x11,
    (jbyte) (jint) 0x77,
    (jbyte) (jint) 0x81,
    (jbyte) (jint) 0xA1,
    (jbyte) (jint) 0x00,
    (jbyte) (jint) 0x03 } count:13];

  return atr;
}

- (jboolean)isOpen {
  return YES;
}

- (EsGobJmulticardApduResponseApdu *)internalTransmitWithByteArray:(IOSByteArray *)apdu {
  NSData *answer = self.transceiver([apdu toNSData]);
  if (answer == nil) {
    @throw create_EsGobJmulticardConnectionApduConnectionException_initWithNSString_(@"No se ha recibido respuesta de la tarjeta");
  }
  return create_EsGobJmulticardApduResponseApdu_initWithByteArray_([IOSByteArray arrayWithNSData:answer]);
}

#pragma mark These methods are out of use

- (NSString *)getTerminalInfoWithInt:(jint)terminal {
  return @"iOS NFC";
}

- (jint)getMaxApduSize {
  return (jint) 0xff;
}

- (IOSLongArray *)getTerminalsWithBoolean:(jboolean)onlyWithCardPresent {
  return [IOSLongArray arrayWithLongs:(jlong[]){ 0LL } count:1];
}

- (id<EsGobJmulticardConnectionApduConnection>)getSubConnection {
  return nil;
}

- (void)open {
}

- (void)setProtocolWithEsGobJmulticardConnectionApduConnectionProtocol:(EsGobJmulticardConnectionApduConnectionProtocol *)p {
}

- (void)addCardConnectionListenerWithEsGobJmulticardConnectionCardConnectionListener:(id<EsGobJmulticardConnectionCardConnectionListener>)ccl {
}

- (void)removeCardConnectionListenerWithEsGobJmulticardConnectionCardConnectionListener:(id<EsGobJmulticardConnectionCardConnectionListener>)ccl {
}

- (void)setTerminalWithInt:(jint)t {
}

- (void)dealloc {
  [_transceiver release];
  [super dealloc];
}

@end
