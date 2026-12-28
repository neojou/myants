package com.neojou.myants.render3d.actors

import com.neojou.tools.LogLevel
import com.neojou.tools.MyLog
import de.fabmax.kool.Assets
import kotlin.coroutines.cancellation.CancellationException

/**
 * Turns a glb load result into a parsed model, or null when the renderer must keep its
 * procedural fallback (#52). A missing file, a bad header or a truncated file never throws:
 * each writes one WARN line naming the asset and the fallback.
 */
internal fun <T : Any> parseGlbOrFallback(
    label: String,
    fallback: String,
    loaded: Result<ByteArray>,
    warn: (String) -> Unit = { MyLog.add("RENDER", it, LogLevel.WARN) },
    parse: (ByteArray) -> T,
): T? {
    val bytes = loaded.getOrElse { err ->
        warn("$label glTF missing: ${err.message}. Using the $fallback.")
        return null
    }
    return try {
        parse(bytes)
    } catch (err: Throwable) {
        warn("$label glTF failed: ${err.message}. Using the $fallback.")
        null
    }
}

/**
 * Loader-level entry used by the renderers (#52): reads [path] through [loadBlob] (kool's default asset loader by default),
 * then hands the result to [parseGlbOrFallback]. Returns null when the renderer must keep its
 * procedural mesh: a missing file, a bad header, a truncated file, or a loader that throws
 * (except coroutine cancellation, which is rethrown). Each failure writes one WARN line.
 */
internal suspend fun <T : Any> loadGlbOrFallback(
    path: String,
    label: String,
    fallback: String,
    warn: (String) -> Unit = { MyLog.add("RENDER", it, LogLevel.WARN) },
    loadBlob: suspend (String) -> Result<ByteArray> = { Assets.defaultLoader.loadBlob(it).map { blob -> blob.toArray() } },
    parse: (ByteArray) -> T,
): T? {
    val loaded = try {
        loadBlob(path)
    } catch (err: CancellationException) {
        throw err
    } catch (err: Throwable) {
        Result.failure(err)
    }
    return parseGlbOrFallback(label, fallback, loaded, warn, parse)
}
