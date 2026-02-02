import ByteSized

/// A wrapper type for densely packed arrays of 12 bit values
public struct PackedArray: Sendable {
    public let data: [UInt16]

    /// Extract a dense array from a byte stream. In order to extract `N` values `N * (3 / 8)` bytes are needed.
    /// > Warning: This function will panic if the provided byte buffer is too small.
    /// - Parameter bytes: The byte buffer from which the dense array should be extracted.
    /// - Parameter length: The number of values in the array.
    public init(from bytes: inout some ByteSlice & ~Copyable, length: Int) {
        var data = [UInt16](repeating: 0, count: length)
        var offset = 0
        var current = bytes.readUInt16(endianness: .big)
        for i in 0..<length {
            var position = 0
            while position < 12 {
                let bitsToRead = min(12 - position, 16 - offset)
                data[i] |=
                    ((current << offset) >> (16 - bitsToRead)) << (12 - bitsToRead - position)
                position += bitsToRead
                offset += bitsToRead

                if offset == 16 {
                    offset = 0
                    if i != length - 1 {
                        current = bytes.readUInt16(endianness: .big)
                    }
                }
            }
        }

        /* var data = [UInt16]()
        var reader = BitReader()
        
        for _ in 0..<length {
            data.append(UInt16.init(reader: &reader, data: &bytes, width: 12, endianness: .big))
        } */

        self.data = data
    }
}
