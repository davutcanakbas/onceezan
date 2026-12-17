package com.onceezan.app

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.location.LocationManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.view.View
import android.widget.AdapterView
import android.widget.ArrayAdapter
import android.widget.CheckBox
import android.widget.EditText
import android.widget.Spinner
import android.widget.TextView
import androidx.activity.result.contract.ActivityResultContracts
import androidx.appcompat.app.AlertDialog
import androidx.appcompat.app.AppCompatActivity
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat
import com.google.android.material.materialswitch.MaterialSwitch
import java.text.Collator
import java.util.Locale

class MainActivity : AppCompatActivity() {
    private lateinit var districts: List<District>
    private lateinit var provinces: List<String>
    private var filling = false
    private var ready = false
    private var currentIl = ""
    private var gpsLat: Double? = null
    private var gpsLon: Double? = null
    private var gpsIl = ""
    private var gpsIlce = ""

    private val notificationPermission = registerForActivityResult(
        ActivityResultContracts.RequestPermission(),
    ) { }

    private val locationPermission = registerForActivityResult(
        ActivityResultContracts.RequestPermission(),
    ) { granted ->
        if (granted) readLocation() else setStatus(getString(R.string.status_no_location))
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_main)
        districts = Places.load(this)
        val collator = Collator.getInstance(Locale("tr", "TR"))
        provinces = districts.map { it.il }.distinct().sortedWith(collator)
        val prefs = Prefs(this)
        findViewById<EditText>(R.id.downInput).setText(prefs.fadeDownSeconds.toString())
        findViewById<EditText>(R.id.quietInput).setText(prefs.quietMinutes.toString())
        findViewById<EditText>(R.id.upInput).setText(prefs.fadeUpSeconds.toString())
        findViewById<CheckBox>(R.id.fajrBox).isChecked = prefs.prayerEnabled("fajr")
        findViewById<CheckBox>(R.id.dhuhrBox).isChecked = prefs.prayerEnabled("dhuhr")
        findViewById<CheckBox>(R.id.asrBox).isChecked = prefs.prayerEnabled("asr")
        findViewById<CheckBox>(R.id.maghribBox).isChecked = prefs.prayerEnabled("maghrib")
        findViewById<CheckBox>(R.id.ishaBox).isChecked = prefs.prayerEnabled("isha")
        findViewById<MaterialSwitch>(R.id.enabledSwitch).isChecked = prefs.enabled
        findViewById<CheckBox>(R.id.bootBox).isChecked = prefs.startOnBoot
        fillProvinces(prefs.il, prefs.ilce)
        val savedLat = prefs.latitude
        val savedLon = prefs.longitude
        if (savedLat != null && savedLon != null) {
            showTimes(savedLat, savedLon)
            setStatus(getString(R.string.status_saved))
        }
        findViewById<Spinner>(R.id.ilSpinner).onItemSelectedListener = object : AdapterView.OnItemSelectedListener {
            override fun onItemSelected(parent: AdapterView<*>?, view: View?, position: Int, id: Long) {
                if (!ready || filling) return
                val il = provinces[position]
                if (il == currentIl) return
                currentIl = il
                fillDistricts(il, null)
                showSelectedTimes()
            }

            override fun onNothingSelected(parent: AdapterView<*>?) = Unit
        }
        findViewById<Spinner>(R.id.ilceSpinner).onItemSelectedListener = object : AdapterView.OnItemSelectedListener {
            override fun onItemSelected(parent: AdapterView<*>?, view: View?, position: Int, id: Long) {
                if (!ready || filling) return
                showSelectedTimes()
            }

            override fun onNothingSelected(parent: AdapterView<*>?) = Unit
        }
        findViewById<View>(R.id.locateButton).setOnClickListener { askLocation() }
        findViewById<View>(R.id.saveButton).setOnClickListener { save() }
        findViewById<View>(R.id.previewButton).setOnClickListener { preview() }
        findViewById<View>(R.id.notifyButton).setOnClickListener { askNotifications() }
        findViewById<View>(R.id.alarmButton).setOnClickListener { askExactAlarm() }
        findViewById<View>(R.id.listenerButton).setOnClickListener { askListener() }
        ready = true
        askNotifications()
        Schedule.schedule(this)
    }

    private fun fillProvinces(selectedIl: String, selectedIlce: String) {
        val ilSpinner = findViewById<Spinner>(R.id.ilSpinner)
        ilSpinner.adapter = ArrayAdapter(this, android.R.layout.simple_spinner_dropdown_item, provinces)
        val index = provinces.indexOf(selectedIl).coerceAtLeast(0)
        filling = true
        currentIl = provinces.getOrElse(index) { provinces.first() }
        ilSpinner.setSelection(index)
        fillDistricts(currentIl, selectedIlce)
        filling = false
    }

    private fun fillDistricts(il: String, selected: String?) {
        val names = districts.filter { it.il == il }.map { it.ilce }
        val spinner = findViewById<Spinner>(R.id.ilceSpinner)
        filling = true
        spinner.adapter = ArrayAdapter(this, android.R.layout.simple_spinner_dropdown_item, names)
        val index = if (selected == null) 0 else names.indexOf(selected).coerceAtLeast(0)
        spinner.setSelection(index)
        filling = false
    }

    private fun askLocation() {
        if (ContextCompat.checkSelfPermission(this, Manifest.permission.ACCESS_COARSE_LOCATION) != PackageManager.PERMISSION_GRANTED) {
            locationPermission.launch(Manifest.permission.ACCESS_COARSE_LOCATION)
            return
        }
        readLocation()
    }

    private fun readLocation() {
        val manager = getSystemService(LocationManager::class.java)
        val location = listOf(LocationManager.NETWORK_PROVIDER, LocationManager.PASSIVE_PROVIDER)
            .firstNotNullOfOrNull { provider ->
                try {
                    if (manager.isProviderEnabled(provider)) manager.getLastKnownLocation(provider) else null
                } catch (_: SecurityException) {
                    null
                }
            }
        if (location == null || location.latitude !in -90.0..90.0 || location.longitude !in -180.0..180.0) {
            setStatus(getString(R.string.status_no_location))
            return
        }
        val near = Places.nearest(districts, location.latitude, location.longitude) ?: return
        gpsLat = location.latitude
        gpsLon = location.longitude
        gpsIl = near.il
        gpsIlce = near.ilce
        fillProvinces(near.il, near.ilce)
        showTimes(location.latitude, location.longitude)
        setStatus("${near.il} / ${near.ilce}. Kaydet'e bas.")
    }

    private fun save() {
        val selected = selectedDistrict()
        if (selected == null) {
            setStatus(getString(R.string.status_need_place))
            return
        }
        val prefs = Prefs(this)
        val checks = prayerChecks()
        if (checks.values.none { it }) {
            setStatus(getString(R.string.status_need_prayer))
            return
        }
        val useGps = gpsLat != null && gpsLon != null && selected.il == gpsIl && selected.ilce == gpsIlce
        prefs.mode = if (useGps) "gps" else "manual"
        prefs.il = selected.il
        prefs.ilce = selected.ilce
        prefs.latitude = if (useGps) gpsLat else selected.lat
        prefs.longitude = if (useGps) gpsLon else selected.lon
        prefs.fadeDownSeconds = number(R.id.downInput, 5, 5, 180)
        prefs.quietMinutes = number(R.id.quietInput, 2, 1, 30)
        prefs.fadeUpSeconds = number(R.id.upInput, 5, 5, 180)
        prefs.enabled = findViewById<MaterialSwitch>(R.id.enabledSwitch).isChecked
        prefs.startOnBoot = findViewById<CheckBox>(R.id.bootBox).isChecked
        for ((key, enabled) in checks) prefs.setPrayerEnabled(key, enabled)
        Schedule.schedule(this)
        showTimes(prefs.latitude ?: return, prefs.longitude ?: return)
        setStatus(getString(R.string.status_saved))
    }

    private fun preview() {
        val prefs = Prefs(this)
        if (!prefs.located) {
            setStatus(getString(R.string.status_no_location))
            return
        }
        if (Schedule.active(this, System.currentTimeMillis()) != null) {
            setStatus("Şu an ezan vakti. Bitince deneyebilirsin.")
            return
        }
        QuietService.start(this, Actions.PREVIEW)
        setStatus(getString(R.string.status_preview))
    }

    private fun showSelectedTimes() {
        val district = selectedDistrict() ?: return
        val latitude = if (district.il == gpsIl && district.ilce == gpsIlce && gpsLat != null) gpsLat else district.lat
        val longitude = if (district.il == gpsIl && district.ilce == gpsIlce && gpsLon != null) gpsLon else district.lon
        if (latitude != null && longitude != null) showTimes(latitude, longitude)
    }

    private fun showTimes(latitude: Double, longitude: Double) {
        val today = java.time.LocalDate.now()
        val times = PrayerTimes.calculate(latitude, longitude, today.year, today.monthValue, today.dayOfMonth)
        val labels = listOf("Sabah", "Öğle", "İkindi", "Akşam", "Yatsı")
        findViewById<TextView>(R.id.timeText).text = PrayerTimes.keys.zip(labels).joinToString("\n") { (key, label) ->
            "$label  ${times[key] ?: "--:--"}"
        }
    }

    private fun selectedDistrict(): District? {
        val il = findViewById<Spinner>(R.id.ilSpinner).selectedItem as? String ?: return null
        val ilce = findViewById<Spinner>(R.id.ilceSpinner).selectedItem as? String ?: return null
        return districts.firstOrNull { it.il == il && it.ilce == ilce }
    }

    private fun prayerChecks(): Map<String, Boolean> = mapOf(
        "fajr" to findViewById<CheckBox>(R.id.fajrBox).isChecked,
        "dhuhr" to findViewById<CheckBox>(R.id.dhuhrBox).isChecked,
        "asr" to findViewById<CheckBox>(R.id.asrBox).isChecked,
        "maghrib" to findViewById<CheckBox>(R.id.maghribBox).isChecked,
        "isha" to findViewById<CheckBox>(R.id.ishaBox).isChecked,
    )

    private fun number(id: Int, default: Int, low: Int, high: Int): Int {
        val text = findViewById<EditText>(id).text?.toString()?.trim().orEmpty()
        return (text.toIntOrNull() ?: default).coerceIn(low, high)
    }

    private fun askNotifications() {
        if (Build.VERSION.SDK_INT < 33) return
        if (ContextCompat.checkSelfPermission(this, Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED) return
        notificationPermission.launch(Manifest.permission.POST_NOTIFICATIONS)
    }

    private fun askExactAlarm() {
        if (Build.VERSION.SDK_INT < 31) return
        val intent = Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM)
        intent.data = Uri.parse("package:$packageName")
        startActivity(intent)
    }

    private fun askListener() {
        val enabled = NotificationManagerCompat.getEnabledListenerPackages(this).contains(packageName)
        if (enabled) {
            setStatus("Müzik durdurma izni açık.")
            return
        }
        AlertDialog.Builder(this)
            .setTitle(R.string.listener_title)
            .setMessage(R.string.listener_body)
            .setPositiveButton("Aç") { _, _ ->
                startActivity(Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS))
            }
            .setNegativeButton("Vazgeç", null)
            .show()
    }

    private fun setStatus(text: String) {
        findViewById<TextView>(R.id.statusText).text = text
    }
}
