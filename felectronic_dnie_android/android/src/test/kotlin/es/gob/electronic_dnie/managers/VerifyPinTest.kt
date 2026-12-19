package es.gob.electronic_dnie.managers

import es.gob.electronic_dnie.card.CardCredentials
import es.gob.electronic_dnie.utils.DSDNIeConnectionException
import es.gob.electronic_dnie.utils.DSDNIeLockedPINException
import es.gob.electronic_dnie.utils.DSDNIeWrongPINException
import es.gob.jmulticard.card.AuthenticationModeLockedException
import es.gob.jmulticard.card.BadPinException
import es.gob.jmulticard.card.dnie.Dnie
import es.gob.jmulticard.connection.ApduConnection
import org.junit.Assert.assertEquals
import org.junit.Assert.assertThrows
import org.junit.Test
import org.mockito.Mockito.doThrow
import org.mockito.Mockito.mock
import org.mockito.Mockito.verify

class VerifyPinTest {

    private val card = mock(Dnie::class.java)
    private val connection = mock(ApduConnection::class.java)
    private val credentials = CardCredentials("123456", "password1", "SIGN")

    private fun verifyPin() =
        DNIeReaderManager { _, _ -> card }.verifyPin(connection, credentials)

    @Test
    fun `makes the card check the PIN`() {
        verifyPin()

        verify(card).openSecureChannelIfNotAlreadyOpened()
    }

    @Test
    fun `a wrong PIN fails with the attempts left`() {
        doThrow(BadPinException(2)).`when`(card).openSecureChannelIfNotAlreadyOpened()

        val error = assertThrows(DSDNIeWrongPINException::class.java) { verifyPin() }
        assertEquals(2, error.remainingRetries)
    }

    @Test
    fun `a locked card and a lost one are told apart`() {
        doThrow(AuthenticationModeLockedException())
            .doThrow(IllegalStateException())
            .`when`(card).openSecureChannelIfNotAlreadyOpened()

        assertThrows(DSDNIeLockedPINException::class.java) { verifyPin() }
        assertThrows(DSDNIeConnectionException::class.java) { verifyPin() }
    }
}
