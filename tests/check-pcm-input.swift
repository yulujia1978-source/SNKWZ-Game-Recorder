import AVFoundation
import CoreMedia

@main
struct CheckPCMInput {
    static func main() {
        let normalizer = AudioNormalizer()
        for (samples, expected) in [
            ([Int16(8_192)], [0.25, 0.25]),
            ([Int16(8_192), -16_384], [0.25, -0.5]),
            ([Int16(8_192), -16_384, 24_576, -32_768], [0.25, -0.5]),
            ([Int16(-8_192), 16_384], [-0.25, 0.5])
        ] {
            let frames = 480
            let sample = makePCMBuffer(samples, frames: frames)
            guard let output = normalizer.convert(sample), let channels = output.floatChannelData else {
                fatalError("Unable to normalize \(samples.count)-channel PCM")
            }
            precondition(output.format == stereoFloat && output.frameLength == frames)
            for channel in 0..<2 {
                for frame in 0..<frames {
                    precondition(abs(Double(channels[channel][frame]) - expected[channel]) < 0.001)
                }
            }
        }
        precondition(normalizer.formatRevision == 4)
        print("PASS: mono, stereo, and four-channel PCM without channel labels")
    }

    private static func makePCMBuffer(_ sampleValues: [Int16], frames: Int) -> CMSampleBuffer {
        let frameBytes = sampleValues.count * MemoryLayout<Int16>.size
        var stream = AudioStreamBasicDescription(
            mSampleRate: 48_000, mFormatID: kAudioFormatLinearPCM,
            mFormatFlags: kAudioFormatFlagIsSignedInteger | kAudioFormatFlagIsPacked,
            mBytesPerPacket: UInt32(frameBytes), mFramesPerPacket: 1,
            mBytesPerFrame: UInt32(frameBytes), mChannelsPerFrame: UInt32(sampleValues.count),
            mBitsPerChannel: 16, mReserved: 0
        )
        var description: CMAudioFormatDescription?
        precondition(CMAudioFormatDescriptionCreate(
            allocator: kCFAllocatorDefault, asbd: &stream, layoutSize: 0, layout: nil,
            magicCookieSize: 0, magicCookie: nil, extensions: nil, formatDescriptionOut: &description
        ) == noErr)

        let sampleCount = frames * sampleValues.count
        let samples = (0..<sampleCount).map { sampleValues[$0 % sampleValues.count] }
        let byteCount = frames * frameBytes
        var data: CMBlockBuffer?
        precondition(CMBlockBufferCreateWithMemoryBlock(
            allocator: kCFAllocatorDefault, memoryBlock: nil, blockLength: byteCount,
            blockAllocator: kCFAllocatorDefault, customBlockSource: nil, offsetToData: 0,
            dataLength: byteCount, flags: kCMBlockBufferAssureMemoryNowFlag, blockBufferOut: &data
        ) == noErr)
        samples.withUnsafeBytes { bytes in
            precondition(CMBlockBufferReplaceDataBytes(with: bytes.baseAddress!, blockBuffer: data!,
                                                       offsetIntoDestination: 0, dataLength: byteCount) == noErr)
        }

        var sample: CMSampleBuffer?
        precondition(CMAudioSampleBufferCreateReadyWithPacketDescriptions(
            allocator: kCFAllocatorDefault, dataBuffer: data!, formatDescription: description!,
            sampleCount: frames, presentationTimeStamp: .zero, packetDescriptions: nil,
            sampleBufferOut: &sample
        ) == noErr)
        return sample!
    }
}
