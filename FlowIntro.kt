// SPDX-License-Identifier: GPL-3.0-only
package dev.wahha.wtube

import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.fadeOut
import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.tween
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.*
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

/** A non-interactive startup overlay. The underlying player and navigation stay composed. */
@Composable
fun FlowIntro(content: @Composable () -> Unit) {
    var finished by rememberSaveable { mutableStateOf(false) }
    val progress = remember { Animatable(if (finished) 1f else 0f) }
    LaunchedEffect(Unit) {
        if (!finished) {
            progress.animateTo(1f, tween(650))
            finished = true
        }
    }
    Box(Modifier.fillMaxSize()) {
        content()
        AnimatedVisibility(visible = !finished, exit = fadeOut(tween(220))) {
            Box(Modifier.fillMaxSize().background(
                Brush.radialGradient(listOf(Color(0xFF302050), Color(0xFF101019)))
            ), contentAlignment = Alignment.Center) {
                Column(horizontalAlignment = Alignment.CenterHorizontally,
                    modifier = Modifier.graphicsLayer {
                        alpha = 0.35f + 0.65f * progress.value
                        scaleX = 0.84f + 0.16f * progress.value
                        scaleY = scaleX
                    }) {
                    val shape = RoundedCornerShape(30.dp)
                    Box(Modifier.size(108.dp).clip(shape)
                        .background(Brush.linearGradient(listOf(Color(0xFF8B5CF6), Color(0xFF292044))))
                        .border(1.dp, Color(0x88FFFFFF), shape),
                        contentAlignment = Alignment.Center) {
                        Text("F▷", color = Color.White, fontSize = 42.sp, fontWeight = FontWeight.Bold)
                    }
                    Spacer(Modifier.height(20.dp))
                    Text("FlowTube", color = Color.White, fontSize = 29.sp, fontWeight = FontWeight.SemiBold)
                }
            }
        }
    }
}
