package com.example.video2audionnew

import android.media.MediaCodec
import android.media.MediaExtractor
import android.media.MediaFormat
import android.media.MediaMuxer
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.nio.ByteBuffer

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.yourapp/audio_extractor"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "extractAudio") {
                    val videoPath = call.argument<String>("videoPath")
                    val outputPath = call.argument<String>("outputPath")
                    
                    if (videoPath != null && outputPath != null) {
                        try {
                            extractAudio(videoPath, outputPath)
                            result.success(outputPath)
                        } catch (e: Exception) {
                            result.error("EXTRACTION_ERROR", e.message, null)
                        }
                    } else {
                        result.error("INVALID_ARGUMENTS", "Paths cannot be null", null)
                    }
                } else {
                    result.notImplemented()
                }
            }
    }

    private fun extractAudio(videoPath: String, outputPath: String) {
        val extractor = MediaExtractor()
        extractor.setDataSource(videoPath)
        
        var audioTrackIndex = -1
        var audioFormat: MediaFormat? = null
        
        // Find audio track
        for (i in 0 until extractor.trackCount) {
            val format = extractor.getTrackFormat(i)
            val mime = format.getString(MediaFormat.KEY_MIME)
            if (mime?.startsWith("audio/") == true) {
                audioTrackIndex = i
                audioFormat = format
                break
            }
        }
        
        if (audioTrackIndex < 0) {
            extractor.release()
            throw Exception("No audio track found in video")
        }
        
        extractor.selectTrack(audioTrackIndex)
        
        // Create muxer for output
        val muxer = MediaMuxer(outputPath, MediaMuxer.OutputFormat.MUXER_OUTPUT_MPEG_4)
        val trackIndex = muxer.addTrack(audioFormat!!)
        muxer.start()
        
        // Extract and write audio data
        val buffer = ByteBuffer.allocate(1024 * 1024)
        val bufferInfo = MediaCodec.BufferInfo()
        
        while (true) {
            bufferInfo.size = extractor.readSampleData(buffer, 0)
            if (bufferInfo.size < 0) break
            
            bufferInfo.presentationTimeUs = extractor.sampleTime
            bufferInfo.flags = extractor.sampleFlags
            
            muxer.writeSampleData(trackIndex, buffer, bufferInfo)
            extractor.advance()
        }
        
        muxer.stop()
        muxer.release()
        extractor.release()
    }
}