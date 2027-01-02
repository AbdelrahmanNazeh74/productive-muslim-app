package com.example.productive_muslim

import android.app.Activity
import android.content.Context
import android.hardware.GeomagneticField
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.os.Build
import android.view.Surface
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import kotlin.math.atan2
import kotlin.math.sqrt

/**
 * Says where the top of the screen points, clockwise from true north.
 *
 * Android's own fused direction is used, which the gyroscope keeps steady, and
 * then turned from magnetic to true north with the world magnetic model. Each
 * event is [heading, sensor status 0 to 3, measured field, the earth's field].
 */
class Compass(private val activity: Activity, messenger: BinaryMessenger) :
    EventChannel.StreamHandler, SensorEventListener {

    private val sensors = activity.getSystemService(Context.SENSOR_SERVICE) as SensorManager
    private var sink: EventChannel.EventSink? = null
    private var declination = 0f
    private var earth = 0.0
    private var field = 0.0
    private var status = SensorManager.SENSOR_STATUS_ACCURACY_HIGH
    private val rotation = FloatArray(9)

    init {
        EventChannel(messenger, "productive_muslim/compass").setStreamHandler(this)
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        val place = arguments as List<*>
        val magnet = sensors.getDefaultSensor(Sensor.TYPE_MAGNETIC_FIELD)
        val direction = sensors.getDefaultSensor(Sensor.TYPE_ROTATION_VECTOR)
            ?: sensors.getDefaultSensor(Sensor.TYPE_GEOMAGNETIC_ROTATION_VECTOR)
        if (magnet == null || direction == null) {
            events.error("no_compass", "This phone has no compass", null)
            return
        }
        val model = GeomagneticField(
            (place[0] as Double).toFloat(),
            (place[1] as Double).toFloat(),
            0f,
            System.currentTimeMillis()
        )
        declination = model.declination
        earth = model.fieldStrength / 1000.0
        field = earth
        sink = events
        sensors.registerListener(this, magnet, SensorManager.SENSOR_DELAY_UI)
        sensors.registerListener(this, direction, SensorManager.SENSOR_DELAY_GAME)
    }

    override fun onCancel(arguments: Any?) = stop()

    fun stop() {
        sensors.unregisterListener(this)
        sink = null
    }

    override fun onAccuracyChanged(sensor: Sensor, accuracy: Int) {
        if (sensor.type == Sensor.TYPE_MAGNETIC_FIELD) status = accuracy
    }

    override fun onSensorChanged(event: SensorEvent) {
        val v = event.values
        if (event.sensor.type == Sensor.TYPE_MAGNETIC_FIELD) {
            val now = sqrt((v[0] * v[0] + v[1] * v[1] + v[2] * v[2]).toDouble())
            field += (now - field) * 0.1
            return
        }
        // Some phones send more than the four numbers this call accepts.
        SensorManager.getRotationMatrixFromVector(rotation, v.copyOf(minOf(v.size, 4)))
        val degrees = Math.toDegrees(heading()) + declination
        sink?.success(listOf((degrees % 360 + 360) % 360, status.toDouble(), field, earth))
    }

    /**
     * Lying flat, the phone points where its top edge points. Held up like a
     * camera, its top edge points to the sky, so it points where its back does.
     */
    private fun heading(): Double {
        val (x, y) = topOfScreen()
        val east = rotation[0] * x + rotation[1] * y
        val north = rotation[3] * x + rotation[4] * y
        val up = rotation[6] * x + rotation[7] * y
        // From 0 at 45 degrees to 1 at 70.
        val upright = ((up - 0.707f) / 0.233f).coerceIn(0f, 1f)
        return atan2(
            (east * (1 - upright) - rotation[2] * upright).toDouble(),
            (north * (1 - upright) - rotation[5] * upright).toDouble()
        )
    }

    /** The sensor speaks of the phone; a tablet may be held sideways. */
    private fun topOfScreen(): Pair<Int, Int> {
        @Suppress("DEPRECATION")
        val display = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            activity.display
        } else {
            activity.windowManager.defaultDisplay
        }
        return when (display?.rotation) {
            Surface.ROTATION_90 -> 1 to 0
            Surface.ROTATION_180 -> 0 to -1
            Surface.ROTATION_270 -> -1 to 0
            else -> 0 to 1
        }
    }
}
