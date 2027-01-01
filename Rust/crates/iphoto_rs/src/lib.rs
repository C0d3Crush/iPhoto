// C-FFI: Swift übergibt gültige Zeiger und passende Längen; Null-Zeiger fängt jede Funktion selbst ab.
#![allow(clippy::not_unsafe_ptr_arg_deref, clippy::too_many_arguments)]

mod blur;
mod exposure;
mod hotpixel;
mod oklab;
mod phash;
mod similarity;
mod waveform;

use hotpixel::HotPixel;

// ── BlurDetector ──────────────────────────────────────────────────────────────

#[no_mangle]
pub extern "C" fn iphoto_blur_score(pixels: *const u8, width: u32, height: u32) -> f64 {
    if pixels.is_null() {
        return 0.0;
    }
    let len = (width as usize) * (height as usize);
    let slice = unsafe { std::slice::from_raw_parts(pixels, len) };
    blur::score(slice, width, height)
}

// ── ExposureDetector ──────────────────────────────────────────────────────────

#[no_mangle]
pub extern "C" fn iphoto_exposure_analyze(
    pixels: *const u8,
    width: u32,
    height: u32,
    shadow_clip: u8,
    highlight_clip: u8,
    out_under: *mut f64,
    out_over: *mut f64,
) {
    if pixels.is_null() || out_under.is_null() || out_over.is_null() {
        return;
    }
    let len = (width as usize) * (height as usize);
    let slice = unsafe { std::slice::from_raw_parts(pixels, len) };
    let mut under = 0.0f64;
    let mut over = 0.0f64;
    exposure::analyze(slice, shadow_clip, highlight_clip, &mut under, &mut over);
    unsafe {
        *out_under = under;
        *out_over = over;
    }
}

// ── PerceptualHash ────────────────────────────────────────────────────────────

#[no_mangle]
pub extern "C" fn iphoto_dhash_pair(
    pixels_9x9: *const u8,
    out_hash_h: *mut u64,
    out_hash_v: *mut u64,
) {
    if pixels_9x9.is_null() || out_hash_h.is_null() || out_hash_v.is_null() {
        return;
    }
    let slice = unsafe { std::slice::from_raw_parts(pixels_9x9, 81) };
    let (h, v) = phash::dhash_pair(slice);
    unsafe {
        *out_hash_h = h;
        *out_hash_v = v;
    }
}

// ── HotPixelAnalyzer ──────────────────────────────────────────────────────────

#[no_mangle]
pub extern "C" fn iphoto_hotpixel_accumulate(sum: *mut f32, rgba_pixels: *const u8, count: u32) {
    if sum.is_null() || rgba_pixels.is_null() {
        return;
    }
    let n = count as usize;
    let sum_slice = unsafe { std::slice::from_raw_parts_mut(sum, n) };
    let rgba_slice = unsafe { std::slice::from_raw_parts(rgba_pixels, n * 4) };
    hotpixel::accumulate(sum_slice, rgba_slice);
}

#[no_mangle]
pub extern "C" fn iphoto_hotpixel_find(
    mean_frame: *const f32,
    count: u32,
    width: u32,
    threshold: f32,
    out_count: *mut u32,
) -> *mut HotPixel {
    if out_count.is_null() {
        return std::ptr::null_mut();
    }
    if mean_frame.is_null() || width == 0 {
        unsafe {
            *out_count = 0;
        }
        return std::ptr::null_mut();
    }
    let slice = unsafe { std::slice::from_raw_parts(mean_frame, count as usize) };
    let result = hotpixel::find(slice, width, threshold);
    let boxed = result.into_boxed_slice();
    unsafe {
        *out_count = boxed.len() as u32;
    }
    Box::into_raw(boxed) as *mut HotPixel
}

#[no_mangle]
pub extern "C" fn iphoto_hotpixel_free(ptr: *mut HotPixel, count: u32) {
    if ptr.is_null() {
        return;
    }
    unsafe {
        drop(Box::from_raw(std::ptr::slice_from_raw_parts_mut(
            ptr,
            count as usize,
        )));
    }
}

// ── OkLab LUT ─────────────────────────────────────────────────────────────────

#[no_mangle]
pub extern "C" fn iphoto_oklab_lut(vibrance: f32, hue_deg: f32, out: *mut f32, size: u32) {
    if out.is_null() || size == 0 {
        return;
    }
    let n = (size as usize).pow(3) * 4;
    let slice = unsafe { std::slice::from_raw_parts_mut(out, n) };
    oklab::build_lut(vibrance, hue_deg, slice, size as usize);
}

#[no_mangle]
pub extern "C" fn iphoto_mean_std(
    values: *const f32,
    count: u32,
    out_mean: *mut f32,
    out_std: *mut f32,
) {
    if values.is_null() || out_mean.is_null() || out_std.is_null() {
        return;
    }
    let slice = unsafe { std::slice::from_raw_parts(values, count as usize) };
    let (mean, std) = hotpixel::mean_std(slice);
    unsafe {
        *out_mean = mean;
        *out_std = std;
    }
}

// ── WaveformAccumulator ───────────────────────────────────────────────────────

#[no_mangle]
pub extern "C" fn iphoto_waveform_accumulate(
    rgba: *const u8,
    w: u32,
    h: u32,
    out_h: u32,
    luma_hist: *mut u32, // 256 u32-Bins
    luma_acc: *mut f32,  // w × out_h
    r_acc: *mut f32,
    g_acc: *mut f32,
    b_acc: *mut f32,
) {
    if rgba.is_null()
        || luma_hist.is_null()
        || luma_acc.is_null()
        || r_acc.is_null()
        || g_acc.is_null()
        || b_acc.is_null()
    {
        return;
    }
    // Ohne Zeilen liefe out_h - 1 über; ein Panic über die C-Grenze beendet die App.
    if w == 0 || h == 0 || out_h == 0 {
        return;
    }
    let ww = w as usize;
    let hh = h as usize;
    let oh = out_h as usize;
    let n_acc = ww * oh;
    let rgba_slice = unsafe { std::slice::from_raw_parts(rgba, ww * hh * 4) };
    let hist_slice = unsafe { std::slice::from_raw_parts_mut(luma_hist, 256) };
    let luma_slice = unsafe { std::slice::from_raw_parts_mut(luma_acc, n_acc) };
    let r_slice = unsafe { std::slice::from_raw_parts_mut(r_acc, n_acc) };
    let g_slice = unsafe { std::slice::from_raw_parts_mut(g_acc, n_acc) };
    let b_slice = unsafe { std::slice::from_raw_parts_mut(b_acc, n_acc) };
    waveform::accumulate(
        rgba_slice, ww, hh, oh, hist_slice, luma_slice, r_slice, g_slice, b_slice,
    );
}

// ── pHash Seed-and-Pull Similarity ────────────────────────────────────────────

/// Seed-and-Pull Gruppensuche auf zwei orthogonalen dHash-Achsen.
/// Gibt heap-allokierten flachen u32-Array zurück (Gruppen-Separator = 0xFFFFFFFF).
/// MUSS mit iphoto_phash_groups_free freigegeben werden.
#[no_mangle]
pub extern "C" fn iphoto_phash_seed_pull_groups(
    hashes_h: *const u64,
    hashes_v: *const u64,
    count: u32,
    max_distance: u32,
    out_len: *mut u32,
) -> *mut u32 {
    if hashes_h.is_null() || hashes_v.is_null() || out_len.is_null() || count < 2 {
        if !out_len.is_null() {
            unsafe {
                *out_len = 0;
            }
        }
        return std::ptr::null_mut();
    }
    let n = count as usize;
    let h_slice = unsafe { std::slice::from_raw_parts(hashes_h, n) };
    let v_slice = unsafe { std::slice::from_raw_parts(hashes_v, n) };
    let result = similarity::seed_pull_groups(h_slice, v_slice, max_distance);
    if result.is_empty() {
        unsafe {
            *out_len = 0;
        }
        return std::ptr::null_mut();
    }
    let boxed = result.into_boxed_slice();
    unsafe {
        *out_len = boxed.len() as u32;
    }
    Box::into_raw(boxed) as *mut u32
}

#[no_mangle]
pub extern "C" fn iphoto_phash_groups_free(ptr: *mut u32, len: u32) {
    if ptr.is_null() {
        return;
    }
    unsafe {
        drop(Box::from_raw(std::ptr::slice_from_raw_parts_mut(
            ptr,
            len as usize,
        )));
    }
}

// Golden-Vektoren: Änderungen an diesen Werten entwerten gecachte Ergebnisse in SQLite.
#[cfg(test)]
mod tests {
    use super::*;

    fn dhash(set: &[usize]) -> (u64, u64) {
        let mut px = [0u8; 81];
        for &i in set {
            px[i] = 1;
        }
        let (mut h, mut v) = (0, 0);
        iphoto_dhash_pair(px.as_ptr(), &mut h, &mut v);
        (h, v)
    }

    #[test]
    fn dhash_bit_order() {
        assert_eq!(dhash(&[]), (0, 0));
        assert_eq!(dhash(&[0]), (1, 1));
        assert_eq!(dhash(&[1]), (1 << 1, 1 << 8));
        assert_eq!(dhash(&[9]), (1 << 8, 1 << 1));
    }

    fn groups(h: &[u64], v: &[u64], max: u32) -> Vec<u32> {
        let mut len = 0;
        let ptr =
            iphoto_phash_seed_pull_groups(h.as_ptr(), v.as_ptr(), h.len() as u32, max, &mut len);
        if ptr.is_null() {
            assert_eq!(len, 0);
            return Vec::new();
        }
        let out = unsafe { std::slice::from_raw_parts(ptr, len as usize) }.to_vec();
        iphoto_phash_groups_free(ptr, len);
        out
    }

    #[test]
    fn similarity_groups_with_separator() {
        const SEP: u32 = u32::MAX;
        let h = [0, 0b111, 0, u64::MAX, u64::MAX];
        assert_eq!(groups(&h, &h, 3), [0, 1, 2, SEP, 3, 4, SEP]);
    }

    #[test]
    fn similarity_needs_both_axes_and_is_not_transitive() {
        assert!(groups(&[0, 0], &[0, u64::MAX], 3).is_empty());
        let h = [0, 0b11, 0b1111];
        assert_eq!(groups(&h, &h, 2), [0, 1, u32::MAX]);
        assert!(groups(&[0], &[0], 3).is_empty());
    }

    #[test]
    fn exposure_thresholds_are_exclusive() {
        let px = [0u8, 9, 10, 245, 246, 255];
        let (mut under, mut over) = (0.0, 0.0);
        iphoto_exposure_analyze(px.as_ptr(), 6, 1, 10, 245, &mut under, &mut over);
        assert_eq!((under, over), (2.0 / 6.0, 2.0 / 6.0));
    }

    #[test]
    fn blur_laplacian_variance() {
        let mut px = [0u8; 12];
        px[5] = 10;
        assert_eq!(iphoto_blur_score(px.as_ptr(), 4, 3), 625.0);
        assert_eq!(iphoto_blur_score(px.as_ptr(), 2, 6), 0.0);
    }

    #[test]
    fn hotpixel_find_free_roundtrip() {
        let mean = [1.0f32, 200.0, 0.0, 250.0];
        let mut count = 0;
        let ptr = iphoto_hotpixel_find(mean.as_ptr(), 4, 2, 100.0, &mut count);
        let found: Vec<_> = unsafe { std::slice::from_raw_parts(ptr, count as usize) }
            .iter()
            .map(|p| (p.x, p.y, p.value))
            .collect();
        iphoto_hotpixel_free(ptr, count);
        assert_eq!(found, [(1, 1, 250.0), (1, 0, 200.0)]);
    }

    /// Kleiner deterministischer Zufallsgenerator (xorshift), damit Fehlschläge reproduzierbar sind.
    struct Rng(u64);
    impl Rng {
        fn next(&mut self) -> u64 {
            self.0 ^= self.0 << 13;
            self.0 ^= self.0 >> 7;
            self.0 ^= self.0 << 17;
            self.0
        }
        fn below(&mut self, n: u64) -> u64 {
            self.next() % n
        }
        fn bytes(&mut self, n: usize) -> Vec<u8> {
            (0..n).map(|_| self.next() as u8).collect()
        }
    }

    #[test]
    fn fuzz_ffi_random_sizes() {
        let mut rng = Rng(0x212);
        for _ in 0..2000 {
            // Auch 0 und 1 als Kantenlänge
            let (w, h) = (rng.below(12) as u32, rng.below(12) as u32);
            let n = (w * h) as usize;
            let gray = rng.bytes(n);
            assert!(iphoto_blur_score(gray.as_ptr(), w, h) >= 0.0);

            let (mut under, mut over) = (-1.0, -1.0);
            let (lo, hi) = (rng.next() as u8, rng.next() as u8);
            iphoto_exposure_analyze(gray.as_ptr(), w, h, lo, hi, &mut under, &mut over);
            assert!((0.0..=1.0).contains(&under) && (0.0..=1.0).contains(&over));

            let rgba = rng.bytes(n * 4);
            let out_h = rng.below(6) as u32;
            let acc = (w * out_h) as usize;
            let mut hist = [0u32; 256];
            let (mut l, mut r, mut g, mut b) = (
                vec![0f32; acc],
                vec![0f32; acc],
                vec![0f32; acc],
                vec![0f32; acc],
            );
            iphoto_waveform_accumulate(
                rgba.as_ptr(),
                w,
                h,
                out_h,
                hist.as_mut_ptr(),
                l.as_mut_ptr(),
                r.as_mut_ptr(),
                g.as_mut_ptr(),
                b.as_mut_ptr(),
            );
            let want = if out_h == 0 { 0 } else { n as u32 };
            assert_eq!(hist.iter().sum::<u32>(), want);
            for channel in [&l, &r, &g, &b] {
                assert_eq!(channel.iter().sum::<f32>(), want as f32);
            }
        }
    }

    #[test]
    fn fuzz_hotpixel_and_similarity() {
        let mut rng = Rng(0x2121);
        for _ in 0..1000 {
            let n = rng.below(40) as usize;
            // Beliebige Bitmuster: auch NaN und Unendlich
            let mean: Vec<f32> = (0..n).map(|_| f32::from_bits(rng.next() as u32)).collect();
            let width = rng.below(6) as u32;
            let mut count = 99;
            let ptr = iphoto_hotpixel_find(mean.as_ptr(), n as u32, width, 0.0, &mut count);
            let expected = if width == 0 {
                0
            } else {
                mean.iter().filter(|&&v| v > 0.0).count()
            };
            assert_eq!(count as usize, expected);
            iphoto_hotpixel_free(ptr, count);

            let h: Vec<u64> = (0..n).map(|_| rng.next()).collect();
            let v: Vec<u64> = (0..n).map(|_| rng.next()).collect();
            let found = groups(&h, &v, rng.below(65) as u32);
            let mut members: Vec<u32> = found.iter().copied().filter(|&i| i != u32::MAX).collect();
            let total = members.len();
            members.sort_unstable();
            members.dedup();
            assert_eq!(
                members.len(),
                total,
                "ein Bild darf nur in einer Gruppe stehen"
            );
            assert!(members.iter().all(|&i| (i as usize) < n));
        }
    }

    #[test]
    fn null_pointers_are_ignored() {
        let (null, null_mut) = (std::ptr::null(), std::ptr::null_mut());
        assert_eq!(iphoto_blur_score(null, 9, 9), 0.0);
        let mut count = 7;
        assert!(iphoto_hotpixel_find(std::ptr::null(), 4, 2, 0.0, &mut count).is_null());
        assert_eq!(count, 0);
        iphoto_hotpixel_free(std::ptr::null_mut(), 0);
        iphoto_phash_groups_free(null_mut, 0);
    }
}
