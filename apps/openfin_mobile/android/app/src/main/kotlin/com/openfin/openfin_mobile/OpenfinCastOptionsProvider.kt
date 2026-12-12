package com.openfin.openfin_mobile

import android.content.Context
import com.google.android.gms.cast.CastMediaControlIntent
import com.google.android.gms.cast.framework.CastOptions
import com.google.android.gms.cast.framework.OptionsProvider
import com.google.android.gms.cast.framework.SessionProvider

/**
 * Google Cast SDK [OptionsProvider] registering Google's Default Media Receiver
 * (`CC1AD845`) for Openfin Android casting sessions.
 */
class OpenfinCastOptionsProvider : OptionsProvider {
    override fun getCastOptions(context: Context): CastOptions {
        return CastOptions.Builder()
            .setReceiverApplicationId(
                CastMediaControlIntent.DEFAULT_MEDIA_RECEIVER_APPLICATION_ID,
            )
            .build()
    }

    override fun getAdditionalSessionProviders(
        context: Context,
    ): List<SessionProvider>? = null
}
