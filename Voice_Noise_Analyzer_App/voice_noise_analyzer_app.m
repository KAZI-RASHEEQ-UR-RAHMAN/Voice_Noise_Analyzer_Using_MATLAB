function voice_noise_analyzer_app

%% ---------------- Shared state (visible to every nested function) ----------------
cleanSignal   = [];   Fs_clean = [];   voiceSourceLabel = 'not set';
noiseSignal   = [];   Fs_noise = [];   noiseSourceLabel = 'not set';
noisySignal   = [];
currentPlayer = [];

%% ---------------- Main figure & tabs ----------------
fig = uifigure('Name','Voice Noise Analyzer - DSP Project','Position',[50 20 1150 860]);
tg  = uitabgroup(fig,'Position',[10 10 1130 830]);

tab1 = uitab(tg,'Title','1. Voice Input');
tab2 = uitab(tg,'Title','2. Noise Input');
tab3 = uitab(tg,'Title','3. Analysis && Playback');

%% ===================== TAB 1: VOICE INPUT =====================
uilabel(tab1,'Text','Step 1 - Provide a clean voice signal: record live or upload a file.', ...
    'FontWeight','bold','Position',[20 700 900 25]);

pnlRecV = uipanel(tab1,'Title','Record from Microphone','Position',[20 520 520 150]);
uilabel(pnlRecV,'Text','Duration (seconds):','Position',[15 95 130 22]);
efVoiceDur = uieditfield(pnlRecV,'numeric','Value',4,'Limits',[1 30],'Position',[150 95 60 22]);
btnRecordVoice = uibutton(pnlRecV,'Text','Start Recording', ...
    'Position',[15 45 220 38],'ButtonPushedFcn',@(b,e) recordVoiceCB());
lblVoiceRecStatus = uilabel(pnlRecV,'Text','Status: idle','Position',[15 10 480 25]);

pnlLoadV = uipanel(tab1,'Title','Upload Voice File','Position',[570 520 520 150]);
btnLoadVoiceFile = uibutton(pnlLoadV,'Text','Browse Files...', ...
    'Position',[15 65 200 40],'ButtonPushedFcn',@(b,e) loadVoiceFileCB());
lblVoiceFileName = uilabel(pnlLoadV,'Text','No file selected yet.','Position',[230 55 270 55],'WordWrap','on');

lblVoiceStatus = uilabel(tab1,'Text','Voice signal: not set yet', ...
    'FontWeight','bold','FontColor',[0 0.35 0.7],'Position',[20 470 1080 30]);
btnPreviewVoice = uibutton(tab1,'Text','Play / Preview Voice', ...
    'Position',[20 420 220 35],'ButtonPushedFcn',@(b,e) playCleanCB());

axVoicePreview = uiaxes(tab1,'Position',[20 20 1080 380]);
title(axVoicePreview,'Waveform Preview'); xlabel(axVoicePreview,'Time (s)'); ylabel(axVoicePreview,'Amplitude');

%% ===================== TAB 2: NOISE INPUT =====================
uilabel(tab2,'Text','Step 2 - Provide a noise signal: generate it, record it, or upload it.', ...
    'FontWeight','bold','Position',[20 700 1080 25]);

pnlSynth = uipanel(tab2,'Title','Synthetic Noise','Position',[20 520 350 150]);
uilabel(pnlSynth,'Text','Type:','Position',[15 95 50 22]);
ddNoiseType = uidropdown(pnlSynth,'Items',{'White Noise','Sinusoidal Tone','Both'}, ...
    'Position',[70 95 260 22]);
uilabel(pnlSynth,'Text','Tone Freq (Hz):','Position',[15 60 100 22]);
efToneFreq = uieditfield(pnlSynth,'numeric','Value',1000,'Limits',[20 5000],'Position',[120 60 80 22]);
btnGenNoise = uibutton(pnlSynth,'Text','Generate', ...
    'Position',[15 15 300 35],'ButtonPushedFcn',@(b,e) genSynthNoiseCB());

pnlRecN = uipanel(tab2,'Title','Record from Microphone','Position',[385 520 350 150]);
uilabel(pnlRecN,'Text','Duration (s):','Position',[15 95 85 22]);
efNoiseDur = uieditfield(pnlRecN,'numeric','Value',3,'Limits',[1 30],'Position',[105 95 60 22]);
btnRecordNoise = uibutton(pnlRecN,'Text','Start Recording', ...
    'Position',[15 45 300 38],'ButtonPushedFcn',@(b,e) recordNoiseCB());
lblNoiseRecStatus = uilabel(pnlRecN,'Text','Status: idle','Position',[15 10 320 25]);

pnlLoadN = uipanel(tab2,'Title','Upload Noise File','Position',[750 520 340 150]);
btnLoadNoiseFile = uibutton(pnlLoadN,'Text','Browse Files...', ...
    'Position',[15 85 200 40],'ButtonPushedFcn',@(b,e) loadNoiseFileCB());
lblNoiseFileName = uilabel(pnlLoadN,'Text','No file selected yet.','Position',[15 10 300 65],'WordWrap','on');

lblNoiseStatus = uilabel(tab2,'Text','Noise signal: not set yet', ...
    'FontWeight','bold','FontColor',[0.7 0.35 0],'Position',[20 470 1080 30]);
btnPreviewNoise = uibutton(tab2,'Text','Play / Preview Noise', ...
    'Position',[20 420 220 35],'ButtonPushedFcn',@(b,e) playNoiseOnlyCB());

axNoisePreview = uiaxes(tab2,'Position',[20 20 1080 380]);
title(axNoisePreview,'Waveform Preview'); xlabel(axNoisePreview,'Time (s)'); ylabel(axNoisePreview,'Amplitude');

%% ===================== TAB 3: ANALYSIS & PLAYBACK =====================
pnlMix = uipanel(tab3,'Title','Mix & Run','Position',[20 700 1090 70]);
uilabel(pnlMix,'Text','Noise mix level (0 = none, 1 = full):','Position',[15 15 220 22]);
sldMixLevel = uislider(pnlMix,'Limits',[0 1],'Value',0.4,'Position',[240 30 260 3]);
btnRunAnalysis = uibutton(pnlMix,'Text','Run Analysis', ...
    'Position',[540 12 200 40],'ButtonPushedFcn',@(b,e) runAnalysisCB());

btnPlayClean = uibutton(tab3,'Text','Play Clean', ...
    'Position',[20 650 170 35],'ButtonPushedFcn',@(b,e) playCleanCB());
btnPlayNoise = uibutton(tab3,'Text','Play Noise Only', ...
    'Position',[200 650 170 35],'ButtonPushedFcn',@(b,e) playNoiseOnlyCB());
btnPlayNoisy = uibutton(tab3,'Text','Play Noisy Voice', ...
    'Position',[380 650 170 35],'ButtonPushedFcn',@(b,e) playNoisyCB(),'Enable','off');
btnStop = uibutton(tab3,'Text','Stop','Position',[560 650 120 35], ...
    'ButtonPushedFcn',@(b,e) stopPlaybackCB());

lblDetection = uilabel(tab3,'Text','Detected noise: --', ...
    'FontWeight','bold','FontColor',[0.75 0 0],'Position',[20 605 1080 35],'WordWrap','on');

ax1 = uiaxes(tab3,'Position',[20 320 520 270]);
xlabel(ax1,'Time (s)'); ylabel(ax1,'Amplitude');
ax2 = uiaxes(tab3,'Position',[560 320 520 270]);
xlabel(ax2,'Time (s)'); ylabel(ax2,'Amplitude');
ax3 = uiaxes(tab3,'Position',[20 20 520 270]);
xlabel(ax3,'Frequency (Hz)'); ylabel(ax3,'Magnitude (dB)');
ax4 = uiaxes(tab3,'Position',[560 20 520 270]);
xlabel(ax4,'Frequency (Hz)'); ylabel(ax4,'Noisy - Clean (dB)');

%% ==================================================================
%%                        NESTED CALLBACKS
%% ==================================================================

    %% ---------- Voice: record ----------
    function recordVoiceCB()
        dur = efVoiceDur.Value;
        try
            FsRec = 44100;
            recObj = audiorecorder(FsRec, 16, 1);
            lblVoiceRecStatus.Text = 'Recording... speak now!';
            drawnow;
            recordblocking(recObj, dur);
            y = getaudiodata(recObj);
            cleanSignal = y / max(abs(y) + eps);
            Fs_clean = FsRec;
            voiceSourceLabel = sprintf('Recorded (%.1f s)', dur);
            lblVoiceRecStatus.Text = 'Recording finished.';
            updateVoiceStatus();
            plotPreview(axVoicePreview, cleanSignal, Fs_clean, 'Clean Voice (recorded)');
        catch ME
            lblVoiceRecStatus.Text = 'Recording failed.';
            uialert(fig, ['Recording failed: ' ME.message ...
                newline 'Check that a microphone is connected and MATLAB has mic permission.'], ...
                'Recording Error');
        end
    end

    %% ---------- Voice: upload ----------
    function loadVoiceFileCB()
        [file, path] = uigetfile({'*.wav;*.mp3;*.flac;*.m4a;*.ogg','Audio Files'; ...
                                   '*.*','All Files'}, 'Select a voice recording');
        if isequal(file,0)
            return; % user cancelled - nothing to do
        end
        try
            [y, FsIn] = audioread(fullfile(path, file));
            y = mean(y, 2); % downmix to mono if stereo
            cleanSignal = y / max(abs(y) + eps);
            Fs_clean = FsIn;
            voiceSourceLabel = sprintf('Loaded file (%s)', file);
            lblVoiceFileName.Text = ['Selected: ' file];
            updateVoiceStatus();
            plotPreview(axVoicePreview, cleanSignal, Fs_clean, 'Clean Voice (loaded)');
        catch ME
            uialert(fig, ['Could not read file: ' ME.message], 'Load Error');
        end
    end

    %% ---------- Noise: synthetic ----------
    function genSynthNoiseCB()
        typ = ddNoiseType.Value;
        toneFreq = efToneFreq.Value;
        if ~isempty(Fs_clean)
            FsN = Fs_clean;
            nSamples = length(cleanSignal);
        else
            FsN = 44100;
            nSamples = FsN * 4;
        end
        tN = (0:nSamples-1)'/FsN;
        switch typ
            case 'White Noise'
                n = randn(nSamples,1);
            case 'Sinusoidal Tone'
                n = sin(2*pi*toneFreq*tN);
            otherwise
                n = randn(nSamples,1) + sin(2*pi*toneFreq*tN);
        end
        noiseSignal = n / max(abs(n) + eps);
        Fs_noise = FsN;
        if strcmp(typ,'White Noise')
            noiseSourceLabel = 'Synthetic: White Noise';
        else
            noiseSourceLabel = sprintf('Synthetic: %s (%.0f Hz)', typ, toneFreq);
        end
        updateNoiseStatus();
        plotPreview(axNoisePreview, noiseSignal, Fs_noise, 'Noise Preview (synthetic)');
    end

    %% ---------- Noise: record ----------
    function recordNoiseCB()
        dur = efNoiseDur.Value;
        try
            FsRec = 44100;
            recObj = audiorecorder(FsRec, 16, 1);
            lblNoiseRecStatus.Text = 'Recording noise...';
            drawnow;
            recordblocking(recObj, dur);
            y = getaudiodata(recObj);
            noiseSignal = y / max(abs(y) + eps);
            Fs_noise = FsRec;
            noiseSourceLabel = sprintf('Recorded noise (%.1f s)', dur);
            lblNoiseRecStatus.Text = 'Recording finished.';
            updateNoiseStatus();
            plotPreview(axNoisePreview, noiseSignal, Fs_noise, 'Noise Preview (recorded)');
        catch ME
            lblNoiseRecStatus.Text = 'Recording failed.';
            uialert(fig, ['Recording failed: ' ME.message ...
                newline 'Check that a microphone is connected and MATLAB has mic permission.'], ...
                'Recording Error');
        end
    end

    %% ---------- Noise: upload ----------
    function loadNoiseFileCB()
        [file, path] = uigetfile({'*.wav;*.mp3;*.flac;*.m4a;*.ogg','Audio Files'; ...
                                   '*.*','All Files'}, 'Select a noise file');
        if isequal(file,0)
            return;
        end
        try
            [y, FsIn] = audioread(fullfile(path, file));
            y = mean(y, 2);
            noiseSignal = y / max(abs(y) + eps);
            Fs_noise = FsIn;
            noiseSourceLabel = sprintf('Loaded file (%s)', file);
            lblNoiseFileName.Text = ['Selected: ' file];
            updateNoiseStatus();
            plotPreview(axNoisePreview, noiseSignal, Fs_noise, 'Noise Preview (loaded)');
        catch ME
            uialert(fig, ['Could not read file: ' ME.message], 'Load Error');
        end
    end

    %% ---------- Analysis: mix + FFT ----------
    function runAnalysisCB()
        if isempty(cleanSignal)
            uialert(fig, 'Add a voice signal first (Tab 1): record or upload.', 'Missing Voice');
            return;
        end
        if isempty(noiseSignal)
            uialert(fig, 'Add a noise signal first (Tab 2): generate, record, or upload.', 'Missing Noise');
            return;
        end

        % Align noise to the voice's sample rate and length
        noiseAligned = resampleSignal(noiseSignal, Fs_clean, Fs_noise);
        Nv = length(cleanSignal);
        if length(noiseAligned) < Nv
            reps = ceil(Nv / length(noiseAligned));
            noiseAligned = repmat(noiseAligned, reps, 1);
        end
        noiseAligned = noiseAligned(1:Nv);
        noiseAligned = noiseAligned / max(abs(noiseAligned) + eps);

        level = sldMixLevel.Value;
        mixed = cleanSignal + level*noiseAligned;
        noisySignal = mixed / max(abs(mixed) + eps); % keep in [-1,1] for safe playback

        t = (0:Nv-1)'/Fs_clean;

        % 3. Time domain
        plot(ax1, t, cleanSignal, 'b', t, noisySignal, 'r');
        legend(ax1, {'Clean','Noisy'}, 'Location','best');
        title(ax1, 'Time Domain: Clean vs Noisy');

        zN = min(Nv, round(0.05*Fs_clean));
        plot(ax2, t(1:zN), cleanSignal(1:zN), 'b', t(1:zN), noisySignal(1:zN), 'r');
        legend(ax2, {'Clean','Noisy'}, 'Location','best');
        title(ax2, 'Zoomed View (first 50 ms)');

        % 4. FFT of both signals
        NFFT = 2^nextpow2(Nv);
        f = Fs_clean/2*linspace(0,1,NFFT/2+1);
        CLEAN_F = fft(cleanSignal, NFFT)/Nv;
        NOISY_F = fft(noisySignal, NFFT)/Nv;
        cleanMag = 2*abs(CLEAN_F(1:NFFT/2+1));
        noisyMag = 2*abs(NOISY_F(1:NFFT/2+1));
        cleanDB = 20*log10(cleanMag + eps);
        noisyDB = 20*log10(noisyMag + eps);

        % 5. Plot spectra together
        plot(ax3, f, cleanDB, 'b', f, noisyDB, 'r');
        legend(ax3, {'Clean','Noisy'}, 'Location','best');
        title(ax3, 'Frequency Spectrum');
        xlim(ax3, [0 Fs_clean/2]);

        % 6. Identify frequency regions where noise is strongest
        diffDB = noisyDB - cleanDB;
        thresh = mean(diffDB) + 2*std(diffDB);
        noiseIdx = diffDB > thresh;

        plot(ax4, f, diffDB, 'k');
        hold(ax4, 'on');
        scatter(ax4, f(noiseIdx), diffDB(noiseIdx), 20, 'r', 'filled');
        yline(ax4, thresh, '--r');
        hold(ax4, 'off');
        title(ax4, 'Difference Spectrum (Noise Fingerprint)');
        xlim(ax4, [0 Fs_clean/2]);

        fracFlagged = sum(noiseIdx)/numel(noiseIdx);
        if ~any(noiseIdx)
            lblDetection.Text = 'Detected noise: none above threshold';
        elseif fracFlagged > 0.15
            lblDetection.Text = sprintf('Broadband noise detected across ~%.0f%% of the spectrum (random-noise-like)', fracFlagged*100);
        else
            [~, pk] = max(diffDB);
            lblDetection.Text = sprintf('Narrowband noise detected near %.0f Hz (tone/interference-like)', f(pk));
        end

        btnPlayNoisy.Enable = 'on';
    end

    %% ---------- Playback ----------
    function playCleanCB()
        playSignalHelper(cleanSignal, Fs_clean);
    end
    function playNoiseOnlyCB()
        playSignalHelper(noiseSignal, Fs_noise);
    end
    function playNoisyCB()
        playSignalHelper(noisySignal, Fs_clean);
    end
    function stopPlaybackCB()
        if ~isempty(currentPlayer) && isvalid(currentPlayer) && isplaying(currentPlayer)
            stop(currentPlayer);
        end
    end
    function playSignalHelper(sig, FsSig)
        if isempty(sig)
            uialert(fig, 'Nothing to play yet - add that signal first.', 'No Signal');
            return;
        end
        if ~isempty(currentPlayer) && isvalid(currentPlayer) && isplaying(currentPlayer)
            stop(currentPlayer);
        end
        currentPlayer = audioplayer(sig, FsSig);
        play(currentPlayer);
    end

    %% ---------- Small helpers ----------
    function updateVoiceStatus()
        lblVoiceStatus.Text = sprintf('Voice signal: %s | %.1f s @ %d Hz', ...
            voiceSourceLabel, length(cleanSignal)/Fs_clean, Fs_clean);
    end
    function updateNoiseStatus()
        lblNoiseStatus.Text = sprintf('Noise signal: %s | %.1f s @ %d Hz', ...
            noiseSourceLabel, length(noiseSignal)/Fs_noise, Fs_noise);
    end
    function plotPreview(axH, sig, FsSig, ttl)
        tt = (0:length(sig)-1)'/FsSig;
        plot(axH, tt, sig, 'b');
        title(axH, ttl); xlabel(axH,'Time (s)'); ylabel(axH,'Amplitude');
    end
    function y = resampleSignal(x, targetFs, originalFs)
        if targetFs == originalFs
            y = x;
            return;
        end
        try
            y = resample(x, targetFs, originalFs); % needs Signal Processing Toolbox
        catch
            % Toolbox-free fallback: linear interpolation resample
            nOld = length(x);
            durSec = nOld/originalFs;
            nNew = max(1, round(durSec*targetFs));
            told = (0:nOld-1)/originalFs;
            tnew = (0:nNew-1)/targetFs;
            y = interp1(told, x, tnew, 'linear', 0)';
        end
    end

end