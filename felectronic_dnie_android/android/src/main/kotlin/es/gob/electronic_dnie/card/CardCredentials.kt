package es.gob.electronic_dnie.card

import es.gob.electronic_dnie.utils.DNIeSignType

/** What opens a DNIe, and which of its two certificates to use. */
class CardCredentials(val can: String, val pin: String, certificateType: String) {

    val signType: DNIeSignType =
        if (certificateType == "AUTH") DNIeSignType.AUTH else DNIeSignType.SIGN
}
