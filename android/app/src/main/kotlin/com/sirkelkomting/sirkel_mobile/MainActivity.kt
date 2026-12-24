package com.sirkelkomting.sirkel_mobile

import android.content.Context
import android.media.AudioAttributes
import android.media.AudioManager
import android.media.SoundPool
import android.util.Log
import io.flutter.FlutterInjector
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.ConcurrentHashMap
import kotlin.concurrent.thread

/**
 * 9-J22: selain menampung Flutter, memutar suara pendek yang diminta sisi Dart
 * (lib/core/utils/suara.dart) lewat satu MethodChannel.
 *
 * Suara hanya pelengkap: semua kegagalannya berhenti di sini, dan aplikasi tetap
 * terbuka seperti biasa.
 */
class MainActivity : FlutterActivity() {
    private var kanalSuara: MethodChannel? = null
    private var pemutar: PemutarSuara? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        try {
            // Tombol volume mengatur aliran media, juga saat tidak ada yang berbunyi.
            volumeControlStream = AudioManager.STREAM_MUSIC
            val baru = PemutarSuara(applicationContext)
            pemutar = baru
            kanalSuara = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, KANAL).apply {
                setMethodCallHandler { panggilan, hasil ->
                    if (panggilan.method == "putar") {
                        (panggilan.arguments as? String)?.let(baru::putar)
                        hasil.success(null)
                    } else {
                        hasil.notImplemented()
                    }
                }
            }
        } catch (galat: Exception) {
            Log.w(TAG, "Suara tidak tersedia", galat)
        }
    }

    /** Pasangan configureFlutterEngine: dipanggil Flutter saat Activity ditutup. */
    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        kanalSuara?.setMethodCallHandler(null)
        kanalSuara = null
        pemutar?.lepas()
        pemutar = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    private companion object {
        const val KANAL = "sirkel/suara"
    }
}

private const val TAG = "SirkelSuara"

/**
 * 9-J22: SoundPool berisi semua WAV di assets/suara/, dengan aliran media dan
 * tanpa meminta fokus audio, jadi musik pengguna tidak berhenti.
 *
 * Berkasnya dimuat di utas latar belakang. Yang belum siap, gagal dimuat, atau
 * tidak dikenal → diam.
 */
private class PemutarSuara(private val konteks: Context) {
    private val kolam: SoundPool = SoundPool.Builder()
        .setMaxStreams(MAKS_BERSAMAAN)
        .setAudioAttributes(
            AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_MEDIA)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build(),
        )
        .build()

    /** Nama berkas tanpa akhiran → nomornya di SoundPool. */
    private val nomor = ConcurrentHashMap<String, Int>()

    /** Nomor yang selesai dimuat. */
    private val siap = ConcurrentHashMap<Int, Boolean>()

    @Volatile
    private var dilepas = false

    init {
        kolam.setOnLoadCompleteListener { _, id, status ->
            if (status == 0) siap[id] = true
        }
        thread(name = "muat-suara", isDaemon = true) { muatSemua() }
    }

    private fun muatSemua() {
        try {
            val folder = FlutterInjector.instance().flutterLoader()
                .getLookupKeyForAsset("assets/suara")
            val berkas = konteks.assets.list(folder).orEmpty()
                .filter { it.endsWith(AKHIRAN) }
                // Pembuka dipakai lebih dulu, sejak frame pertama.
                .sortedByDescending { it.startsWith("pembuka") }
            for (nama in berkas) {
                if (dilepas) return
                muat(folder, nama)
            }
        } catch (galat: Exception) {
            Log.w(TAG, "Daftar suara tidak terbaca", galat)
        }
    }

    /** Satu berkas yang gagal tidak menghentikan yang lain. */
    private fun muat(folder: String, nama: String) {
        try {
            konteks.assets.openFd("$folder/$nama").use {
                nomor[nama.removeSuffix(AKHIRAN)] = kolam.load(it, 1)
            }
        } catch (galat: Exception) {
            Log.w(TAG, "Suara gagal dimuat: $nama", galat)
        }
    }

    fun putar(nama: String) {
        try {
            val id = nomor[nama] ?: return
            if (dilepas || !siap.containsKey(id) || !bolehBerbunyi()) return
            kolam.play(id, 1f, 1f, 1, 0, 1f)
        } catch (galat: Exception) {
            Log.w(TAG, "Suara gagal diputar: $nama", galat)
        }
    }

    /** HP dalam mode senyap atau getar → diam, walau volume medianya menyala. */
    private fun bolehBerbunyi(): Boolean {
        val audio = konteks.getSystemService(Context.AUDIO_SERVICE) as? AudioManager
        return audio?.ringerMode == AudioManager.RINGER_MODE_NORMAL
    }

    fun lepas() {
        dilepas = true
        kolam.setOnLoadCompleteListener(null)
        kolam.release()
    }

    private companion object {
        /** Cukup untuk seluruh cerita Splash, jadi yang baru tidak memotong yang lama. */
        const val MAKS_BERSAMAAN = 8
        const val AKHIRAN = ".wav"
    }
}
