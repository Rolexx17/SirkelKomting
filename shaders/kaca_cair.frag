#version 460 core

// 9-J11: tepi kaca membelokkan gambar di belakangnya, seperti tepi lensa.
// Dipakai lewat ImageFilter.shader (lib/shared/widgets/kaca_cair.dart); hanya
// berjalan di Impeller.

#include <flutter/runtime_effect.glsl>

precision highp float;

// Diisi mesin: ukuran tekstur masukan. Wajib uniform float yang pertama.
uniform vec2 uUkuran;

// Diisi dari Dart, semuanya dalam piksel fisik.
uniform vec4 uKotak;      // kaca di layar: kiri, atas, lebar, tinggi
uniform vec2 uLayar;      // ukuran layar; batas wajar ukuran tekstur
uniform float uRadius;    // sudut kaca
uniform float uTepi;      // lebar tepi yang membelok
uniform float uKekuatan;  // 0 = tanpa pembelokan, 1 = penuh
uniform float uPeriksa;   // 1 = warnai tepi menurut cabang yang dipakai

// Diisi mesin: gambar di belakang kaca. Wajib sampler yang pertama.
uniform sampler2D uGambar;

out vec4 fragColor;

// Selisih ukuran yang masih dianggap sama (pembulatan piksel).
const float SAMA = 3.0;

// Tekstur yang lebih besar dari sekian kali layar dianggap tidak dikenal.
const float BATAS_LAYAR = 1.25;

// Pisah warna: merah dibelokkan sedikit kurang, biru sedikit lebih.
const float PISAH = 0.08;

// Jarak bertanda ke tepi kotak membulat; negatif = di dalam.
float jarakTepi(vec2 p, vec2 setengah, float r) {
  vec2 q = abs(p) - setengah + vec2(r);
  return min(max(q.x, q.y), 0.0) + length(max(q, vec2(0.0))) - r;
}

vec4 ambil(vec2 titik) {
  vec2 uv = clamp(titik / uUkuran, vec2(0.0), vec2(1.0));
#if defined(IMPELLER_TARGET_OPENGLES) && !defined(IMPELLER_OPENGLES_UNFLIPPED_DEPRECATED)
  uv.y = 1.0 - uv.y;
#endif
  return texture(uGambar, uv);
}

void main() {
  vec2 titik = FlutterFragCoord().xy;

  // Tekstur masukan bisa seukuran kaca, atau mulai dari titik asal layar dan
  // menutupi kacanya (seukuran layar, atau hanya sampai tepi kanan & bawah
  // kaca): koordinatnya tetap koordinat layar. Ukuran lain berarti letak
  // kacanya tidak diketahui, jadi gambarnya dibiarkan apa adanya.
  vec2 bedaKaca = abs(uUkuran - uKotak.zw);
  vec2 sisa = uUkuran - (uKotak.xy + uKotak.zw);
  vec2 lebih = uUkuran - uLayar * BATAS_LAYAR;
  float seukuranKaca = max(bedaKaca.x, bedaKaca.y) <= SAMA ? 1.0 : 0.0;
  float menutupi = min(sisa.x, sisa.y) >= -SAMA ? 1.0 : 0.0;
  float wajar = max(lebih.x, lebih.y) <= 0.0 ? 1.0 : 0.0;
  float dariAsal = menutupi * wajar;
  float cocok = max(seukuranKaca, dariAsal);

  vec2 lokal = titik - uKotak.xy * (1.0 - seukuranKaca);
  vec2 setengah = uKotak.zw * 0.5;
  vec2 p = lokal - setengah;
  float d = jarakTepi(p, setengah, uRadius);

  // 1 tepat di tepi, 0 mulai uTepi ke arah dalam.
  float dekat = clamp(1.0 + d / max(uTepi, 1.0), 0.0, 1.0);
  float belok = dekat * dekat * uKekuatan * cocok;

  vec4 warna = ambil(titik);
  if (belok > 0.0) {
    // Arah keluar dari tepi terdekat (gradien jaraknya).
    vec2 arah = vec2(
      jarakTepi(p + vec2(1.0, 0.0), setengah, uRadius) -
        jarakTepi(p - vec2(1.0, 0.0), setengah, uRadius),
      jarakTepi(p + vec2(0.0, 1.0), setengah, uRadius) -
        jarakTepi(p - vec2(0.0, 1.0), setengah, uRadius)
    );
    float panjang = length(arah);
    if (panjang > 0.001) {
      // Sampel diambil dari sisi dalam, sehingga tidak pernah di luar tekstur
      // walau teksturnya hanya seukuran kaca.
      vec2 geser = -(arah / panjang) * uTepi * belok;
      warna.r = ambil(titik + geser * (1.0 - PISAH)).r;
      warna.g = ambil(titik + geser).g;
      warna.b = ambil(titik + geser * (1.0 + PISAH)).b;
    }
  }

  if (uPeriksa > 0.5) {
    // Hijau = dari titik asal, biru = seukuran kaca, merah = tidak cocok.
    vec3 tanda = vec3(1.0 - cocok, dariAsal * (1.0 - seukuranKaca), seukuranKaca);
    // Tidak cocok: letak tepinya tidak diketahui, jadi seluruhnya diwarnai.
    float kuat = cocok > 0.5 ? step(0.5, dekat) : 1.0;
    warna.rgb = mix(warna.rgb, tanda, 0.6 * kuat);
  }
  fragColor = warna;
}
