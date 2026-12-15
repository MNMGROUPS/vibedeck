package io.github.aedev.flow.ui.components.shared

import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.material3.MaterialTheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.BlendMode
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.CompositingStrategy
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.PathFillType
import androidx.compose.ui.graphics.StrokeJoin
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.drawscope.scale
import androidx.compose.ui.graphics.drawscope.translate
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.graphics.vector.PathParser
import androidx.compose.ui.unit.dp
import kotlinx.coroutines.delay
import kotlin.math.exp
import kotlin.math.ln
import kotlin.math.max
import kotlin.math.sin

/** Tracks whether the opening dive has played during this process lifetime. */
object OpenTubeOpening {
    var played = false
}

private const val MARK_VIEWPORT = 108f

// VIbedeck brand mark in 108x108 coordinate space
private const val VIBEDECK_V_PATH =
    "M28.5,35 L39.5,35 L52.8,63.5 L55.2,63.5 L68.5,35 L79.5,35 L58.5,77 L49.5,77 Z"
private const val VIBEDECK_PLAY_PATH =
    "M50.0,33.3 L60.1,39.1 C61.0,39.6 61.0,40.4 60.1,40.9 L50.0,46.7 C49.1,47.2 48.2,46.6 48.2,45.6 L48.2,34.4 C48.2,33.4 49.1,32.8 50.0,33.3 Z"
private const val VIBEDECK_MASK_PATH =
    "M54,21 A33,33 0 1,0 54,87 A33,33 0 1,0 54,21 Z"

/**
 * OpenAnimation: The VIbedeck mark takes over from the system splash at 240dp, settles with a light gleam,
 * and then dives forward into the app UI with exponential expansion and hardware DstOut punching.
 */
@Composable
fun OpenTubeOpeningReveal(
    onDive: (Float) -> Unit,
    onDone: () -> Unit,
    modifier: Modifier = Modifier,
) {
    val vPath = remember { PathParser().parsePathString(VIBEDECK_V_PATH).toPath() }
    val playPath = remember { PathParser().parsePathString(VIBEDECK_PLAY_PATH).toPath() }
    val maskPath = remember { PathParser().parsePathString(VIBEDECK_MASK_PATH).toPath().apply { fillType = PathFillType.EvenOdd } }
    val brandColor = MaterialTheme.colorScheme.primary
    val playColor = MaterialTheme.colorScheme.onBackground
    val fieldColor = MaterialTheme.colorScheme.background

    val settle = remember { Animatable(0f) }
    val dive = remember { Animatable(0f) }
    val done by rememberUpdatedState(onDone)
    val report by rememberUpdatedState(onDive)

    LaunchedEffect(Unit) {
        settle.animateTo(1f, tween(SETTLE_MS, easing = CubicBezierEasing(0.2f, 0f, 0f, 1f)))
        delay(HOLD_MS)
        dive.animateTo(1f, tween(DIVE_MS, easing = CubicBezierEasing(0.6f, 0f, 0.85f, 0.35f))) {
            report(value)
        }
        report(1f)
        OpenTubeOpening.played = true
        done()
    }

    Canvas(
        modifier =
            modifier
                .fillMaxSize()
                .graphicsLayer {
                    val d = dive.value
                    compositingStrategy =
                        if (d > 0.03f && d < 0.98f) {
                            CompositingStrategy.Offscreen
                        } else {
                            CompositingStrategy.Auto
                        }
                },
    ) {
        val d = dive.value
        val st = settle.value
        val base = 240.dp.toPx() / MARK_VIEWPORT
        val breathe = 1f + 0.04f * sin(Math.PI.toFloat() * st)
        val s = base * breathe * exp(ln(ZOOM) * d * d)
        val window = smooth(0.04f, 0.28f, d)
        val fade = 1f - smooth(0.82f, 1f, d)
        val maxDim = max(size.width, size.height)
        val markScreenSize = s * MARK_VIEWPORT

        if (fade > 0f) {
            drawRect(fieldColor, alpha = fade)
        }

        val rim = Stroke(width = RIM.toPx() / s, join = StrokeJoin.Round)

        translate(center.x - MARK_VIEWPORT / 2f * s, center.y - MARK_VIEWPORT / 2f * s) {
            scale(s, s, pivot = Offset.Zero) {
                // Initial logo rendering: Dynamic theme gold V + warm ivory/ink play facet
                if (window < 1f) {
                    val alpha = (1f - window).coerceIn(0f, 1f)
                    drawPath(vPath, brandColor, alpha = alpha)
                    drawPath(playPath, playColor, alpha = alpha)
                }

                // Specular sweep band across the mark while settling
                if (st in 0.05f..0.98f && d == 0f) {
                    val x = -20f + 150f * st
                    val sweepBrush =
                        Brush.linearGradient(
                            listOf(
                                Color.Transparent,
                                Color.White.copy(alpha = 0.85f),
                                Color.Transparent,
                            ),
                            start = Offset(x - 16f, 20f),
                            end = Offset(x + 16f, 88f),
                        )
                    drawPath(vPath, sweepBrush, blendMode = BlendMode.SrcAtop)
                    drawPath(playPath, sweepBrush, blendMode = BlendMode.SrcAtop)
                }

                // Window punch through into the app
                if (window > 0f && markScreenSize < maxDim * 2.8f) {
                    drawPath(maskPath, Color.Black, alpha = window, blendMode = BlendMode.DstOut)
                }

                // Outline rim highlighting the expanding portal
                if (fade > 0f && markScreenSize < maxDim * 2.5f) {
                    drawPath(maskPath, brandColor, alpha = fade * 0.9f, style = rim)
                }
            }
        }
    }
}

private fun smooth(
    from: Float,
    to: Float,
    x: Float,
): Float {
    val t = ((x - from) / (to - from)).coerceIn(0f, 1f)
    return t * t * (3f - 2f * t)
}

private val RIM = 2.5.dp
private const val SETTLE_MS = 480
private const val HOLD_MS = 60L
private const val DIVE_MS = 650
private const val ZOOM = 85f
