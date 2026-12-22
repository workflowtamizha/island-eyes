package com.workflowtamizha.islandeyes

import android.animation.ObjectAnimator
import android.animation.ValueAnimator
import android.app.Activity
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Bundle
import android.view.Gravity
import android.view.View
import android.view.animation.AccelerateDecelerateInterpolator
import android.widget.Button
import android.widget.FrameLayout
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView

// Island Eyes Android — original free cute-eyes app. No login, no payments.
class MainActivity : Activity() {
    private val styles = listOf("Kawaii 👀", "Cat 😺", "Mecha 🤖", "Odd Eye 👁️", "Rings ◎◎", "Yuki ❄️")
    private val moods = listOf("Blink 😌", "Happy 😊", "Sleepy 😴", "Hearts 😍", "Stars 🤩")
    private var si = 0
    private var mi = 0

    // Original candy palette, rotated per chip so the UI feels colourful.
    private val palettes = listOf(
        intArrayOf(Color.rgb(255, 90, 140), Color.rgb(255, 165, 45)),
        intArrayOf(Color.rgb(0, 190, 220), Color.rgb(60, 110, 255)),
        intArrayOf(Color.rgb(160, 80, 255), Color.rgb(255, 90, 180)),
        intArrayOf(Color.rgb(30, 220, 180), Color.rgb(0, 170, 190)),
        intArrayOf(Color.rgb(255, 140, 40), Color.rgb(255, 210, 60)),
        intArrayOf(Color.rgb(90, 90, 240), Color.rgb(0, 200, 230))
    )

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val density = resources.displayMetrics.density
        fun dp(value: Int): Int = (value * density).toInt()

        // ---- Ambient root: deep gradient + slowly drifting colour orbs ----
        val root = FrameLayout(this).apply {
            background = GradientDrawable(
                GradientDrawable.Orientation.TL_BR,
                intArrayOf(
                    Color.rgb(18, 20, 61),
                    Color.rgb(82, 31, 133),
                    Color.rgb(184, 51, 122)
                )
            )
        }

        fun orb(sizeDp: Int, colors: IntArray, gravity: Int,
                marginX: Int, marginY: Int, alpha: Int,
                driftX: Float, driftY: Float, durationMs: Long): View {
            val view = View(this).apply {
                background = GradientDrawable(
                    GradientDrawable.Orientation.TL_BR, colors
                ).apply {
                    shape = GradientDrawable.OVAL
                    gradientType = GradientDrawable.RADIAL_GRADIENT
                    gradientRadius = dp(sizeDp).toFloat()
                    setAlpha(alpha)
                }
                layoutParams = FrameLayout.LayoutParams(dp(sizeDp), dp(sizeDp)).apply {
                    this.gravity = gravity
                    leftMargin = dp(marginX)
                    topMargin = dp(marginY)
                    rightMargin = dp(marginX)
                    bottomMargin = dp(marginY)
                }
            }
            root.addView(view)
            ObjectAnimator.ofFloat(view, "translationX", 0f, driftX).apply {
                duration = durationMs
                repeatCount = ValueAnimator.INFINITE
                repeatMode = ValueAnimator.REVERSE
                interpolator = AccelerateDecelerateInterpolator()
                start()
            }
            ObjectAnimator.ofFloat(view, "translationY", 0f, driftY).apply {
                duration = durationMs + 1600
                repeatCount = ValueAnimator.INFINITE
                repeatMode = ValueAnimator.REVERSE
                interpolator = AccelerateDecelerateInterpolator()
                start()
            }
            return view
        }

        orb(320, intArrayOf(Color.rgb(0, 200, 235), Color.rgb(60, 90, 255)),
            Gravity.TOP or Gravity.START, -110, -120, 130, 55f, 40f, 7000)
        orb(300, intArrayOf(Color.rgb(255, 90, 160), Color.rgb(255, 150, 60)),
            Gravity.TOP or Gravity.END, -100, 90, 120, -48f, 60f, 8200)
        orb(340, intArrayOf(Color.rgb(150, 70, 255), Color.rgb(80, 60, 220)),
            Gravity.BOTTOM or Gravity.START, -120, -110, 130, 62f, -44f, 7600)
        orb(220, intArrayOf(Color.rgb(40, 230, 190), Color.rgb(0, 190, 220)),
            Gravity.BOTTOM or Gravity.END, -70, 130, 95, -40f, -56f, 6400)

        // ---- Scrollable content above the orbs ----
        val scroll = ScrollView(this).apply {
            isFillViewport = true
            overScrollMode = View.OVER_SCROLL_NEVER
        }
        val content = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER_HORIZONTAL
            setPadding(dp(22), dp(34), dp(22), dp(36))
        }
        scroll.addView(
            content,
            FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT,
                FrameLayout.LayoutParams.WRAP_CONTENT
            )
        )
        root.addView(
            scroll,
            FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT,
                FrameLayout.LayoutParams.MATCH_PARENT
            )
        )
        setContentView(root)

        fun rounded(colors: IntArray, radiusDp: Float,
                    strokeWidth: Int = 0, strokeColor: Int = Color.TRANSPARENT): GradientDrawable =
            GradientDrawable(GradientDrawable.Orientation.LEFT_RIGHT, colors).apply {
                cornerRadius = dp(radiusDp.toInt()).toFloat()
                if (strokeWidth > 0) setStroke(dp(strokeWidth), strokeColor)
            }

        fun glassCard(): LinearLayout = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(dp(18), dp(18), dp(18), dp(18))
            background = GradientDrawable().apply {
                setColor(Color.argb(42, 255, 255, 255))
                cornerRadius = dp(26).toFloat()
                setStroke(dp(1), Color.argb(115, 255, 255, 255))
            }
            elevation = dp(8).toFloat()
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            ).apply { topMargin = dp(18) }
        }

        fun cardTitle(text: String): TextView = TextView(this).apply {
            this.text = text
            textSize = 18f
            typeface = Typeface.create(Typeface.DEFAULT, Typeface.BOLD)
            setTextColor(Color.WHITE)
            setPadding(dp(2), 0, 0, dp(14))
        }

        // ---- Header ----
        content.addView(TextView(this).apply {
            text = "✨👀✨"
            textSize = 44f
            gravity = Gravity.CENTER
        })
        content.addView(TextView(this).apply {
            text = "Island Eyes"
            textSize = 40f
            typeface = Typeface.create("sans-serif-rounded", Typeface.BOLD)
            setTextColor(Color.WHITE)
            gravity = Gravity.CENTER
            setShadowLayer(18f, 0f, 6f, Color.argb(150, 160, 70, 255))
            setPadding(0, dp(6), 0, dp(6))
        })
        content.addView(TextView(this).apply {
            text = "Cute anime eyes, right on your phone"
            textSize = 15f
            setTextColor(Color.argb(225, 255, 255, 255))
            gravity = Gravity.CENTER
        })
        content.addView(TextView(this).apply {
            text = "100% FREE  •  NO LOGIN  •  NO PAYMENTS"
            textSize = 12f
            typeface = Typeface.create(Typeface.DEFAULT, Typeface.BOLD)
            letterSpacing = 0.06f
            setTextColor(Color.rgb(255, 220, 110))
            gravity = Gravity.CENTER
            setPadding(dp(18), dp(9), dp(18), dp(9))
            background = rounded(
                intArrayOf(Color.argb(46, 255, 255, 255), Color.argb(46, 255, 255, 255)),
                999f, 1, Color.argb(170, 255, 190, 90)
            )
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.WRAP_CONTENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            ).apply { topMargin = dp(14) }
        })

        // ---- Glowing pill preview ----
        content.addView(TextView(this).apply {
            text = "●  LIVE PREVIEW"
            textSize = 12f
            typeface = Typeface.create(Typeface.DEFAULT, Typeface.BOLD)
            letterSpacing = 0.14f
            setTextColor(Color.argb(220, 255, 255, 255))
            gravity = Gravity.CENTER
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.WRAP_CONTENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            ).apply { topMargin = dp(28); bottomMargin = dp(12) }
        })

        val pill = TextView(this).apply {
            textSize = 62f
            gravity = Gravity.CENTER
            setPadding(dp(46), dp(24), dp(46), dp(24))
            background = GradientDrawable(
                GradientDrawable.Orientation.TL_BR,
                intArrayOf(Color.rgb(13, 13, 36), Color.BLACK, Color.rgb(41, 15, 61))
            ).apply {
                cornerRadius = dp(999).toFloat()
                setStroke(dp(2), Color.argb(90, 255, 255, 255))
            }
        }
        // Gradient halo ring around the black pill simulates the iOS glow.
        val halo = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(dp(4), dp(4), dp(4), dp(4))
            background = rounded(
                intArrayOf(
                    Color.rgb(0, 210, 240), Color.rgb(150, 80, 255),
                    Color.rgb(255, 90, 170), Color.rgb(255, 160, 60)
                ),
                999f
            )
            elevation = dp(16).toFloat()
            addView(pill)
        }
        content.addView(halo)

        val label = TextView(this).apply {
            textSize = 17f
            typeface = Typeface.create(Typeface.DEFAULT, Typeface.BOLD)
            setTextColor(Color.WHITE)
            gravity = Gravity.CENTER
            setPadding(dp(20), dp(10), dp(20), dp(10))
            background = rounded(
                intArrayOf(Color.argb(56, 255, 255, 255), Color.argb(38, 255, 255, 255)),
                999f, 1, Color.argb(120, 255, 255, 255)
            )
            elevation = dp(6).toFloat()
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.WRAP_CONTENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            ).apply { topMargin = dp(18) }
        }
        content.addView(label)

        // ---- Selectable gradient chips inside glass cards ----
        val styleChips = mutableListOf<Button>()
        val moodChips = mutableListOf<Button>()

        fun styleChip(button: Button, text: String, index: Int, selected: Boolean) {
            button.text = if (selected) "✓ $text" else text
            button.typeface = Typeface.create(
                Typeface.DEFAULT, if (selected) Typeface.BOLD else Typeface.NORMAL
            )
            button.background = if (selected) {
                rounded(palettes[index % palettes.size], 999f, 2,
                    Color.argb(235, 255, 255, 255))
            } else {
                rounded(
                    intArrayOf(Color.argb(40, 255, 255, 255), Color.argb(28, 255, 255, 255)),
                    999f, 1, Color.argb(90, 255, 255, 255)
                )
            }
            button.elevation = if (selected) dp(9).toFloat() else dp(2).toFloat()
            button.scaleX = if (selected) 1.04f else 1f
            button.scaleY = if (selected) 1.04f else 1f
        }

        fun refresh() {
            pill.text = when (mi) {
                0 -> "👀"; 1 -> "😊"; 2 -> "😴"; 3 -> "😍"; else -> "🤩"
            }
            label.text = "${styles[si]}  •  ${moods[mi]}"
            styleChips.forEachIndexed { index, chip ->
                styleChip(chip, styles[index], index, index == si)
            }
            moodChips.forEachIndexed { index, chip ->
                styleChip(chip, moods[index], index, index == mi)
            }
        }

        fun addChipRows(card: LinearLayout, options: List<String>,
                        chips: MutableList<Button>, onPick: (Int) -> Unit) {
            options.chunked(3).forEachIndexed { rowIndex, rowOptions ->
                val row = LinearLayout(this).apply {
                    orientation = LinearLayout.HORIZONTAL
                    layoutParams = LinearLayout.LayoutParams(
                        LinearLayout.LayoutParams.MATCH_PARENT,
                        LinearLayout.LayoutParams.WRAP_CONTENT
                    ).apply { if (rowIndex > 0) topMargin = dp(10) }
                }
                rowOptions.forEachIndexed { columnIndex, option ->
                    val index = rowIndex * 3 + columnIndex
                    val chip = Button(this).apply {
                        textSize = 14f
                        setAllCaps(false)
                        setTextColor(Color.WHITE)
                        setPadding(dp(6), dp(10), dp(6), dp(10))
                        minHeight = 0
                        minimumHeight = 0
                        layoutParams = LinearLayout.LayoutParams(
                            0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f
                        ).apply {
                            if (columnIndex > 0) leftMargin = dp(9)
                        }
                        setOnClickListener { onPick(index); refresh() }
                    }
                    chips.add(chip)
                    row.addView(chip)
                }
                // Keep a short last row the same chip width as full rows.
                repeat(3 - rowOptions.size) {
                    row.addView(View(this).apply {
                        layoutParams = LinearLayout.LayoutParams(
                            0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f
                        ).apply { leftMargin = dp(9) }
                    })
                }
                card.addView(row)
            }
        }

        val styleCard = glassCard().apply { addView(cardTitle("👁️  Eye Style")) }
        addChipRows(styleCard, styles, styleChips) { si = it }
        content.addView(styleCard)

        val moodCard = glassCard().apply {
            addView(cardTitle("💖  Expression"))
        }
        addChipRows(moodCard, moods, moodChips) { mi = it }
        moodCard.addView(TextView(this).apply {
            text = "Tap a chip, or use the buttons below to cycle."
            textSize = 12.5f
            setTextColor(Color.argb(200, 255, 255, 255))
            setPadding(dp(2), dp(14), 0, 0)
        })
        content.addView(moodCard)

        // ---- Gradient action buttons (original cycle actions, kept) ----
        fun gradientButton(text: String, colors: IntArray, fn: () -> Unit): Button =
            Button(this).apply {
                this.text = text
                textSize = 18f
                typeface = Typeface.create(Typeface.DEFAULT, Typeface.BOLD)
                setAllCaps(false)
                setTextColor(Color.WHITE)
                setPadding(dp(16), dp(16), dp(16), dp(16))
                background = rounded(colors, 22f, 1, Color.argb(150, 255, 255, 255))
                elevation = dp(12).toFloat()
                layoutParams = LinearLayout.LayoutParams(
                    LinearLayout.LayoutParams.MATCH_PARENT,
                    LinearLayout.LayoutParams.WRAP_CONTENT
                ).apply { topMargin = dp(16) }
                setOnClickListener { fn(); refresh() }
            }

        content.addView(
            gradientButton(
                "Change Eye Style 🎨",
                intArrayOf(Color.rgb(0, 180, 215), Color.rgb(90, 80, 235))
            ) { si = (si + 1) % styles.size }
        )
        content.addView(
            gradientButton(
                "Change Expression 💖",
                intArrayOf(Color.rgb(255, 90, 140), Color.rgb(255, 165, 45))
            ) { mi = (mi + 1) % moods.size }
        )

        content.addView(TextView(this).apply {
            text = "Made to be cute — 100% free forever ✨"
            textSize = 13f
            setTextColor(Color.argb(205, 255, 255, 255))
            gravity = Gravity.CENTER
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.WRAP_CONTENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            ).apply { topMargin = dp(26) }
        })

        refresh()
    }
}
