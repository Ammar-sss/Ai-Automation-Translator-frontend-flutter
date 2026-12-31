package com.smarttranslator.app

import androidx.credentials.CredentialManager
import androidx.credentials.CustomCredential
import androidx.credentials.GetCredentialRequest
import androidx.credentials.exceptions.GetCredentialException
import com.google.android.libraries.identity.googleid.GetGoogleIdOption
import com.google.android.libraries.identity.googleid.GoogleIdTokenCredential
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch

class MainActivity : FlutterActivity() {
    private val channelName = "smart_translator/social_auth"
    private val mainScope = CoroutineScope(SupervisorJob() + Dispatchers.Main)

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                if (call.method != "googleSignIn") {
                    result.notImplemented()
                } else {
                    signInWithGoogle(call, result)
                }
            }
    }

    private fun signInWithGoogle(call: MethodCall, result: MethodChannel.Result) {
        val nonce = call.argument<String>("nonce")
        val serverClientId = call.argument<String>("serverClientId")
        if (nonce.isNullOrBlank() || serverClientId.isNullOrBlank()) {
            result.error("GOOGLE_SIGN_IN_CONFIGURATION", "Google sign-in is not configured.", null)
            return
        }

        mainScope.launch {
            try {
                val googleOption = GetGoogleIdOption.Builder()
                    .setServerClientId(serverClientId)
                    .setNonce(nonce)
                    .setFilterByAuthorizedAccounts(false)
                    .build()
                val request = GetCredentialRequest.Builder()
                    .addCredentialOption(googleOption)
                    .build()
                val credential = CredentialManager.create(this@MainActivity)
                    .getCredential(this@MainActivity, request)
                    .credential

                if (credential !is CustomCredential ||
                    credential.type != GoogleIdTokenCredential.TYPE_GOOGLE_ID_TOKEN_CREDENTIAL
                ) {
                    result.error("GOOGLE_SIGN_IN_FAILED", "Google sign-in did not return an ID token.", null)
                    return@launch
                }

                result.success(GoogleIdTokenCredential.createFrom(credential.data).idToken)
            } catch (error: GetCredentialException) {
                val code = if (error.type.contains("CANCEL", ignoreCase = true)) {
                    "GOOGLE_SIGN_IN_CANCELLED"
                } else {
                    "GOOGLE_SIGN_IN_FAILED"
                }
                result.error(code, "Google sign-in could not be completed.", null)
            } catch (error: CancellationException) {
                result.error("GOOGLE_SIGN_IN_CANCELLED", "Google sign-in was cancelled.", null)
            } catch (error: Exception) {
                result.error("GOOGLE_SIGN_IN_FAILED", "Google sign-in could not be completed.", null)
            }
        }
    }

    override fun onDestroy() {
        mainScope.cancel()
        super.onDestroy()
    }
}
