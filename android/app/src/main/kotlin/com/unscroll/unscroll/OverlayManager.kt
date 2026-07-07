package com.unscroll.unscroll

import android.annotation.SuppressLint
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.graphics.PixelFormat
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Handler
import android.os.Looper
import android.view.Gravity
import android.view.KeyEvent
import android.view.MotionEvent
import android.view.View
import android.view.WindowManager
import android.widget.Button
import android.widget.FrameLayout
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView

enum class OverlayActionMode { CHECK_IN, BLOCK }

object OverlayManager {
    private val mainHandler = Handler(Looper.getMainLooper())
    private var pillView: LinearLayout? = null
    private var pillCountText: TextView? = null
    private var pillDotView: View? = null
    private var interceptorView: View? = null

    private fun dp(context: Context, value: Float): Int =
        (value * context.resources.displayMetrics.density).toInt()

    private fun moodColor(count: Int): Int = when {
        count >= 150 -> Color.parseColor("#F43F5E") // Fried - Coral
        count >= 60 -> Color.parseColor("#F59E0B")  // Tired - Amber
        else -> Color.parseColor("#34D399")         // Calm - Emerald Glow
    }

    @SuppressLint("ClickableViewAccessibility")
    fun showOrUpdatePill(context: Context, count: Int, language: String) {
        mainHandler.post {
            val wm = context.getSystemService(Context.WINDOW_SERVICE) as? WindowManager ?: return@post
            if (pillView != null) {
                pillCountText?.text = if (language == "id") "$count swipe" else "$count swipes"
                (pillDotView?.background as? GradientDrawable)?.setColor(moodColor(count))
                return@post
            }

            val container = LinearLayout(context).apply {
                orientation = LinearLayout.HORIZONTAL
                gravity = Gravity.CENTER_VERTICAL
                setPadding(dp(context, 14f), dp(context, 8f), dp(context, 14f), dp(context, 8f))
                background = GradientDrawable().apply {
                    shape = GradientDrawable.RECTANGLE
                    cornerRadius = dp(context, 999f).toFloat()
                    setColor(Color.parseColor("#E6101521"))
                    setStroke(dp(context, 1f), Color.parseColor("#4034D399"))
                }
                elevation = dp(context, 8f).toFloat()
            }

            val dot = View(context).apply {
                val sz = dp(context, 9f)
                layoutParams = LinearLayout.LayoutParams(sz, sz).apply {
                    marginEnd = dp(context, 8f)
                }
                background = GradientDrawable().apply {
                    shape = GradientDrawable.OVAL
                    setColor(moodColor(count))
                }
            }

            val label = TextView(context).apply {
                text = if (language == "id") "$count swipe" else "$count swipes"
                setTextColor(Color.parseColor("#F3F6FA"))
                textSize = 13f
                typeface = Typeface.create("sans-serif-medium", Typeface.BOLD)
            }

            container.addView(dot)
            container.addView(label)

            val params = WindowManager.LayoutParams(
                WindowManager.LayoutParams.WRAP_CONTENT,
                WindowManager.LayoutParams.WRAP_CONTENT,
                WindowManager.LayoutParams.TYPE_ACCESSIBILITY_OVERLAY,
                WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                    WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
                PixelFormat.TRANSLUCENT
            ).apply {
                gravity = Gravity.TOP or Gravity.CENTER_HORIZONTAL
                y = dp(context, 42f)
            }

            var initialY = 0
            var initialX = 0
            var touchX = 0f
            var touchY = 0f
            var moved = false

            container.setOnTouchListener { _, event ->
                when (event.action) {
                    MotionEvent.ACTION_DOWN -> {
                        initialX = params.x
                        initialY = params.y
                        touchX = event.rawX
                        touchY = event.rawY
                        moved = false
                        true
                    }
                    MotionEvent.ACTION_MOVE -> {
                        val dx = (event.rawX - touchX).toInt()
                        val dy = (event.rawY - touchY).toInt()
                        if (kotlin.math.abs(dx) > 6 || kotlin.math.abs(dy) > 6) {
                            moved = true
                            params.x = initialX + dx
                            params.y = initialY + dy
                            try {
                                wm.updateViewLayout(container, params)
                            } catch (_: Exception) {
                            }
                        }
                        true
                    }
                    MotionEvent.ACTION_UP -> {
                        if (!moved) {
                            val launch = context.packageManager.getLaunchIntentForPackage(context.packageName)
                            launch?.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            if (launch != null) {
                                try {
                                    context.startActivity(launch)
                                } catch (_: Exception) {
                                }
                            }
                        }
                        true
                    }
                    else -> false
                }
            }

            try {
                wm.addView(container, params)
                pillView = container
                pillCountText = label
                pillDotView = dot
            } catch (_: Exception) {
            }
        }
    }

    fun hidePill(context: Context) {
        mainHandler.post {
            val view = pillView ?: return@post
            val wm = context.getSystemService(Context.WINDOW_SERVICE) as? WindowManager
            try {
                wm?.removeView(view)
            } catch (_: Exception) {
            }
            pillView = null
            pillCountText = null
            pillDotView = null
        }
    }

    private class BreakOverlayScrollView(
        context: Context,
        private val onBack: () -> Unit
    ) : ScrollView(context) {
        override fun dispatchKeyEvent(event: KeyEvent): Boolean {
            if (event.keyCode == KeyEvent.KEYCODE_BACK) {
                if (event.action == KeyEvent.ACTION_UP) {
                    onBack()
                }
                return true
            }
            return super.dispatchKeyEvent(event)
        }
    }

    fun showBreakOverlay(
        context: Context,
        count: Int,
        limit: Int,
        mode: OverlayActionMode,
        language: String,
        onStopHere: () -> Unit,
        onKeepGoing: () -> Unit,
        onSnooze: () -> Unit
    ) {
        mainHandler.post {
            if (interceptorView != null) return@post
            val wm = context.getSystemService(Context.WINDOW_SERVICE) as? WindowManager ?: return@post
            val isId = language == "id"

            val scrollRoot = BreakOverlayScrollView(context) {
                dismissBreakOverlay(context)
                if (mode == OverlayActionMode.BLOCK) onStopHere() else onKeepGoing()
            }.apply {
                isFillViewport = true
                setBackgroundColor(Color.parseColor("#F5090B10"))
            }

            val root = LinearLayout(context).apply {
                orientation = LinearLayout.VERTICAL
                gravity = Gravity.CENTER
                layoutParams = FrameLayout.LayoutParams(
                    FrameLayout.LayoutParams.MATCH_PARENT,
                    FrameLayout.LayoutParams.WRAP_CONTENT
                )
                setPadding(dp(context, 28f), dp(context, 36f), dp(context, 28f), dp(context, 36f))
            }

            val badge = TextView(context).apply {
                text = if (mode == OverlayActionMode.BLOCK) {
                    if (isId) "$limit swipe hari ini" else "$limit swipes today"
                } else {
                    if (isId) "$count swipe berturut-turut" else "$count swipes in a row"
                }
                setTextColor(
                    if (mode == OverlayActionMode.BLOCK) Color.parseColor("#FDA4AF")
                    else Color.parseColor("#34D399")
                )
                textSize = 13f
                typeface = Typeface.DEFAULT_BOLD
                setPadding(dp(context, 16f), dp(context, 8f), dp(context, 16f), dp(context, 8f))
                background = GradientDrawable().apply {
                    cornerRadius = dp(context, 999f).toFloat()
                    setColor(
                        if (mode == OverlayActionMode.BLOCK) Color.parseColor("#29F43F5E")
                        else Color.parseColor("#2410B981")
                    )
                }
            }

            val title = TextView(context).apply {
                text = if (mode == OverlayActionMode.BLOCK) {
                    if (isId) "Cukup untuk hari ini" else "Done for today"
                } else {
                    if (isId) "Masih mau lanjut?" else "Still worth it?"
                }
                setTextColor(Color.parseColor("#F3F6FA"))
                textSize = 28f
                typeface = Typeface.create("sans-serif-medium", Typeface.BOLD)
                gravity = Gravity.CENTER
                setPadding(0, dp(context, 20f), 0, dp(context, 10f))
            }

            val subtitle = TextView(context).apply {
                text = if (mode == OverlayActionMode.BLOCK) {
                    if (isId) "Kamu sudah mencapai batas $limit swipe. Feed diblokir sampai besok."
                    else "You hit your limit of $limit swipes. Feeds stay blocked until tomorrow."
                } else {
                    if (isId) "Dunia nyata jauh lebih berharga daripada endless scrolling."
                    else "The real world holds infinitely more meaning than an endless algorithmic feed."
                }
                setTextColor(Color.parseColor("#94A3B8"))
                textSize = 15f
                gravity = Gravity.CENTER
                setPadding(0, 0, 0, dp(context, 32f))
            }

            fun styledButton(text: String, primary: Boolean, onClick: () -> Unit): Button {
                return Button(context).apply {
                    this.text = text
                    isAllCaps = false
                    textSize = 15f
                    typeface = Typeface.DEFAULT_BOLD
                    setTextColor(if (primary) Color.parseColor("#04140E") else Color.parseColor("#F3F6FA"))
                    background = GradientDrawable().apply {
                        cornerRadius = dp(context, 999f).toFloat()
                        if (primary) {
                            setColor(Color.parseColor("#34D399"))
                        } else {
                            setColor(Color.parseColor("#161D2E"))
                            setStroke(dp(context, 1f), Color.parseColor("#26324A"))
                        }
                    }
                    layoutParams = LinearLayout.LayoutParams(
                        LinearLayout.LayoutParams.MATCH_PARENT,
                        dp(context, 54f)
                    ).apply {
                        bottomMargin = dp(context, 12f)
                    }
                    setOnClickListener {
                        dismissBreakOverlay(context)
                        onClick()
                    }
                }
            }

            root.addView(badge)
            root.addView(title)
            root.addView(subtitle)
            root.addView(
                styledButton(
                    if (isId) "Berhenti di sini" else "Stop here",
                    primary = true,
                    onClick = onStopHere
                )
            )
            if (mode == OverlayActionMode.CHECK_IN) {
                root.addView(
                    styledButton(
                        if (isId) "Lanjut" else "Keep going",
                        primary = false,
                        onClick = onKeepGoing
                    )
                )
            }
            root.addView(
                styledButton(
                    if (isId) "Jeda sampai besok" else "Snooze for today",
                    primary = false,
                    onClick = onSnooze
                )
            )

            scrollRoot.addView(root)

            val params = WindowManager.LayoutParams(
                WindowManager.LayoutParams.MATCH_PARENT,
                WindowManager.LayoutParams.MATCH_PARENT,
                WindowManager.LayoutParams.TYPE_ACCESSIBILITY_OVERLAY,
                WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
                PixelFormat.TRANSLUCENT
            )

            try {
                wm.addView(scrollRoot, params)
                interceptorView = scrollRoot
            } catch (_: Exception) {
            }
        }
    }

    fun dismissBreakOverlay(context: Context) {
        mainHandler.post {
            val view = interceptorView ?: return@post
            val wm = context.getSystemService(Context.WINDOW_SERVICE) as? WindowManager
            try {
                wm?.removeView(view)
            } catch (_: Exception) {
            }
            interceptorView = null
        }
    }
}
