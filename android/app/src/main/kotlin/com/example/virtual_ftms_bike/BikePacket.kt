package com.example.virtual_ftms_bike

data class BikePacket(val speed: Double?, val cadence: Double?, val power: Int?) {
    companion object {
        fun parse(b: ByteArray): BikePacket {
            var i = 0
            fun u16(): Int { require(i + 2 <= b.size); val v = (b[i].toInt() and 255) or ((b[i+1].toInt() and 255) shl 8); i += 2; return v }
            fun skip(n: Int) { require(i+n <= b.size); i += n }
            val f = u16()
            fun has(bit: Int) = f and (1 shl bit) != 0
            val speed = if (!has(0)) u16()/100.0 else null
            if (has(1)) skip(2)
            val cadence = if (has(2)) u16()/2.0 else null
            if (has(3)) skip(2)
            if (has(4)) skip(3)
            if (has(5)) skip(2)
            val power = if (has(6)) u16().toShort().toInt() else null
            return BikePacket(speed, cadence, power)
        }
    }
}
