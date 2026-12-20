import numpy as np

from app.services.audio import MAX_GAIN_DB, normalize_gain
from app.services.audio.vad import energy_vad


def _tone(amplitude: float, seconds: float = 2.0, sr: int = 16000) -> np.ndarray:
    t = np.arange(int(seconds * sr)) / sr
    burst = (t % 1.0) < 0.6  # speech-like bursts with gaps
    return (amplitude * np.sin(2 * np.pi * 300 * t) * burst).astype(np.float32)


def test_quiet_call_is_found_after_gain():
    quiet = _tone(0.002)  # about -54 dBFS: below the energy VAD threshold
    assert energy_vad(quiet) == []
    assert energy_vad(normalize_gain(quiet))


def test_gain_is_capped_and_loud_audio_untouched():
    silent = _tone(1e-5)
    assert np.abs(normalize_gain(silent)).max() <= 1e-5 * 10 ** (MAX_GAIN_DB / 20) + 1e-6
    loud = _tone(0.8)
    assert np.array_equal(normalize_gain(loud), loud)


def test_low_confidence_segments_are_dropped():
    from app.services.asr import ASRSegment, filter_hallucinations

    segs = [ASRSegment(0, 10.6, "katika miaka yote", 0.61), ASRSegment(10.6, 11.9, "Bei za", 0.38),
            ASRSegment(12, 14.2, "Stamba na stamba", 0.27), ASRSegment(15, 25, "maneno ya kweli", 0.42),
            ASRSegment(26, 27, "ndiyo", None)]
    kept, dropped = filter_hallucinations(segs)
    assert [s.text for s in kept] == ["katika miaka yote", "maneno ya kweli", "ndiyo"]
    assert [s.text for s in dropped] == ["Bei za", "Stamba na stamba"]


def test_empty_env_values_mean_unset(monkeypatch):
    """A fresh .env copied from .env.example has empty optional values."""
    from app.config import Settings

    for k in ("LLM_EFFORT", "ASR_MODEL", "LLM_MODEL", "HF_TOKEN", "ASR_OPENAI_BASE_URL", "REVIEW_SCORE_THRESHOLD"):
        monkeypatch.setenv(k, "")
    s = Settings()
    assert s.llm_effort is None and s.asr_model is None and s.asr_openai_base_url is None
    assert s.review_score_threshold == 80.0


def test_broken_silero_falls_back_to_energy_vad(monkeypatch):
    # e.g. the TorchScript model on a PyTorch release without torch.jit
    from app.config import get_settings
    from app.services.audio import vad

    def broken(*a, **k):
        raise AttributeError("module 'torch.jit' has no attribute 'load'")

    monkeypatch.setenv("VAD_BACKEND", "silero")
    get_settings.cache_clear()
    monkeypatch.setattr(vad, "silero_vad", broken)
    try:
        audio = normalize_gain(_tone(0.2))
        assert vad.detect_speech(audio) == vad.merge_regions(energy_vad(audio), duration=2.0, max_len=28.0)
    finally:
        get_settings.cache_clear()
