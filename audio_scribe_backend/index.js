import express from 'express';
import multer from 'multer';
import fs from 'fs';
import path from 'path';
import ffmpeg from 'fluent-ffmpeg';
import ffmpegPath from 'ffmpeg-static';
import wav from 'wav-decoder';
import { pipeline } from '@xenova/transformers';
import { HfInference } from '@huggingface/inference';
import dotenv from 'dotenv';

dotenv.config(); // Load environment variables

ffmpeg.setFfmpegPath(ffmpegPath);

const app = express();
const upload = multer({ dest: 'uploads/' });

// Initialize Hugging Face client
const hf = new HfInference(process.env.HF_TOKEN);

// --- Helper Functions ---

// Clean filler words and extra spaces
function cleanTranscript(text) {
    return text
        .replace(/\b(um+|uh+|like|you know|sort of|kind of|actually|basically)\b/gi, '')
        .replace(/\s+/g, ' ')
        .trim();
}

// Split text into chunks (by word count)
function chunkText(text, maxLength = 900) {
    const words = text.split(' ');
    const chunks = [];
    for (let i = 0; i < words.length; i += maxLength) {
        chunks.push(words.slice(i, i + maxLength).join(' '));
    }
    return chunks;
}

console.log('Loading transcription model...');
const transcriber = await pipeline('automatic-speech-recognition', 'Xenova/whisper-small');
console.log('✅ Model loaded.');

app.post('/process-audio', upload.single('audio'), async (req, res) => {
    try {
        if (!req.file) {
            return res.status(400).json({ error: 'No audio file uploaded.' });
        }

        const inputPath = req.file.path;
        const wavPath = path.join('uploads', `${req.file.filename}.wav`);

        console.log('🎧 Converting audio to WAV format...');
        await new Promise((resolve, reject) => {
            ffmpeg(inputPath)
                .audioFrequency(16000)
                .audioChannels(1)
                .toFormat('wav')
                .on('end', resolve)
                .on('error', reject)
                .save(wavPath);
        });

        console.log('🔊 Decoding WAV to Float32Array...');
        const buffer = fs.readFileSync(wavPath);
        const audioData = await wav.decode(buffer);
        const channelData = audioData.channelData[0];

        console.log('🧠 Transcribing...');
        const transcriptResult = await transcriber(channelData);
        const transcriptText = transcriptResult.text;
        console.log('✅ Transcription complete.');

        // --- Summarization Logic ---
        console.log('📝 Cleaning transcript...');
        const cleanedTranscript = cleanTranscript(transcriptText);

        console.log('📚 Splitting into chunks...');
        const chunks = chunkText(cleanedTranscript);
        const summaries = [];

        console.log(`🧩 ${chunks.length} chunk(s) to summarize.`);

        for (const [index, chunk] of chunks.entries()) {
            console.log(`Summarizing chunk ${index + 1}/${chunks.length}...`);
            const summaryResult = await hf.summarization({
                model: 'sshleifer/distilbart-cnn-12-6',
                inputs: chunk,
            });
            summaries.push(summaryResult.summary_text);
        }

        const combinedSummary = summaries.join(' ');

        console.log('✅ Summarization complete.');

        // Cleanup temporary files
        fs.unlinkSync(inputPath);
        fs.unlinkSync(wavPath);

        res.json({
            transcript: cleanedTranscript,
            summary: combinedSummary,
        });

    } catch (error) {
        console.error('❌ Error processing audio:', error);
        res.status(500).json({ error: error.message });
    }
});

app.listen(3001, () => {
    console.log('✅ Server running at http://localhost:3001');
});
