package com.workflowtamizha.islandeyes
import android.app.Activity
import android.graphics.Color
import android.graphics.drawable.GradientDrawable
import android.os.Bundle
import android.widget.*
// Island Eyes Android — original free cute-eyes app. No login, no payments.
class MainActivity : Activity() {
    private val styles=listOf("Kawaii 👀","Cat 😺","Mecha 🤖","Odd Eye 👁️","Rings ◎◎","Yuki ❄️")
    private val moods=listOf("Blink 😌","Happy 😊","Sleepy 😴","Hearts 😍","Stars 🤩")
    private var si=0; private var mi=0
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val root=LinearLayout(this).apply{orientation=LinearLayout.VERTICAL; setPadding(56,80,56,56); gravity=android.view.Gravity.CENTER_HORIZONTAL
            background=GradientDrawable(GradientDrawable.Orientation.TL_BR,intArrayOf(Color.rgb(28,30,70),Color.rgb(90,40,140),Color.rgb(200,60,130))) }
        setContentView(root)
        root.addView(TextView(this).apply{text="✨ Island Eyes ✨"; textSize=34f; setTextColor(Color.WHITE); gravity=android.view.Gravity.CENTER})
        root.addView(TextView(this).apply{text="Free • No login • No payments"; textSize=15f; setTextColor(Color.rgb(255,215,150)); gravity=android.view.Gravity.CENTER; setPadding(0,10,0,40)})
        val pill=TextView(this).apply{textSize=64f; gravity=android.view.Gravity.CENTER; setPadding(40,56,40,56)
            background=GradientDrawable().apply{setColor(Color.BLACK); cornerRadius=180f; setStroke(4,Color.rgb(140,150,220))} }
        root.addView(pill)
        val label=TextView(this).apply{textSize=20f; setTextColor(Color.WHITE); gravity=android.view.Gravity.CENTER; setPadding(0,32,0,32)}
        root.addView(label)
        fun refresh(){ pill.text=when(mi){0->"👀";1->"😊";2->"😴";3->"😍";else->"🤩"}; label.text="${styles[si]}  •  ${moods[mi]}" }
        fun btn(t:String,c1:Int,c2:Int,fn:()->Unit)=Button(this).apply{text=t; textSize=18f; setTextColor(Color.WHITE)
            background=GradientDrawable(GradientDrawable.Orientation.LEFT_RIGHT,intArrayOf(c1,c2)).apply{cornerRadius=44f}
            layoutParams=LinearLayout.LayoutParams(-1,-2).apply{topMargin=20}; setOnClickListener{fn(); refresh()} }
        root.addView(btn("Change Eye Style 🎨",Color.rgb(0,170,200),Color.rgb(90,80,230)){ si=(si+1)%styles.size })
        root.addView(btn("Change Expression 💖",Color.rgb(255,90,140),Color.rgb(255,165,45)){ mi=(mi+1)%moods.size })
        refresh()
    }
}
