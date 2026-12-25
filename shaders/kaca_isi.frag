#version 460 core

// 9-J17: alas kartu & tombol yang membelokkan latar halaman di belakangnya. Latar
// itu satu gambar yang sudah matang (GambarMatang), jadi shader ini membacanya
// sendiri sebagai tekstur: tanpa BackdropFilter, tanpa lapisan tambahan, dan tanpa
// membaca layar. Dipakai lewat Paint.shader (lib/shared/widgets/kaca_isi.dart);
// semua nilai optik, warna, dan cahaya dikirim dari sana. Hasilnya pekat.
//
// 9-J18: lebih halus: geseran & kepekatannya naik perlahan tanpa batas yang
// terlihat, dan tepinya hanya satu garis cahaya tipis.

#include <flutter/runtime_effect.glsl>

precision highp float;

// Semua jarak dalam piksel logis.
uniform vec2 uUkuran;     // ukuran alas
uniform vec4 uLetak;      // alas di atas latar: kiri, atas, lebar, tinggi
uniform vec2 uLatar;      // ukuran latar
uniform vec4 uSudut;      // sudut kiri atas, kanan atas, kanan bawah, kiri bawah
uniform vec4 uIsi;        // warna isi, dan kepekatannya di tengah
uniform vec4 uOptik;      // lebar tepi melengkung, geseran terjauh, jarak dari
                          // tepi sampai isinya penuh, kepekatan isi di tepi
uniform vec4 uTerang;     // warna cahaya, dan kuat garis tepinya
uniform vec4 uCahaya;     // arah datang cahaya (x, y), garis dasar, garis di sisi
                          // yang membelakangi cahaya
uniform vec4 uKilau;      // letak garis, lebar garis, lebar kilau, kuat kilau
uniform vec4 uLapis;      // lapisan tekan di atas semuanya
uniform vec4 uKeadaan;    // hadir (0-1), gambar garis tepi (0/1), balik y (0/1),
                          // periksa (0 = tidak, 1 = warnai tepi, 2 = uji arah)

uniform sampler2D uTajam;   // latar seperti yang tampil di layar
uniform sampler2D uLembut;  // latar yang sama, diburamkan

out vec4 fragColor;

// Pisah warna: merah dibelokkan sedikit kurang, biru sedikit lebih.
const float PISAH = 0.05;

// Gambar tajam menggantikan yang lembut mulai dari sini ke arah tepi.
const float TAJAM = 1.25;

// Bentuk peralihan kepekatan isi; < 1 = lebih cepat penuh.
const float PANGKAT_ISI = 0.62;

// Peralihan yang awal & akhirnya rata (smootherstep).
float halus5(float t) {
  return t * t * t * (t * (6.0 * t - 15.0) + 10.0);
}

// Jarak bertanda ke tepi kotak membulat; negatif = di dalam.
float jarakTepi(vec2 p, vec2 setengah) {
  float atas = p.x < 0.0 ? uSudut.x : uSudut.y;
  float bawah = p.x < 0.0 ? uSudut.w : uSudut.z;
  float r = p.y < 0.0 ? atas : bawah;
  vec2 q = abs(p) - setengah + vec2(r);
  return min(max(q.x, q.y), 0.0) + length(max(q, vec2(0.0))) - r;
}

// Titik alas -> koordinat tekstur latar. Satu-satunya tempat arah y ditentukan.
vec2 diLatar(vec2 titik) {
  vec2 uv = (uLetak.xy + titik * uLetak.zw / uUkuran) / uLatar;
  uv = clamp(uv, vec2(0.0), vec2(1.0));
  return vec2(uv.x, mix(uv.y, 1.0 - uv.y, uKeadaan.z));
}

void main() {
  vec2 titik = FlutterFragCoord().xy;

  // Uji arah (KacaIsi.muat): gambar uji apa adanya.
  if (uKeadaan.w > 1.5) {
    fragColor = vec4(texture(uTajam, titik / uUkuran).rgb, 1.0);
    return;
  }

  vec2 setengah = uUkuran * 0.5;
  vec2 p = titik - setengah;
  float d = jarakTepi(p, setengah);

  // Arah keluar dari tepi terdekat (gradien jaraknya).
  vec2 arah = vec2(
    jarakTepi(p + vec2(0.5, 0.0), setengah) -
      jarakTepi(p - vec2(0.5, 0.0), setengah),
    jarakTepi(p + vec2(0.0, 0.5), setengah) -
      jarakTepi(p - vec2(0.0, 0.5), setengah)
  );
  float panjang = length(arah);
  vec2 n = panjang > 0.001 ? arah / panjang : vec2(0.0);

  // t: 1 tepat di tepi, 0 mulai lebar tepi ke arah dalam. Geserannya t^3: tidak
  // curam di tepi dan hilang tanpa bekas di sisi dalam, jadi bentuk di baliknya
  // melengkung, tidak patah.
  float t = clamp(1.0 + d / max(uOptik.x, 1.0), 0.0, 1.0);
  vec2 geser = n * (t * t * t * uOptik.y);

  // Tengah lembut seperti di balik kaca es, tepi tajam dan tertekuk.
  float g = halus5(clamp(t * TAJAM, 0.0, 1.0));
  vec3 warna = texture(uLembut, diLatar(titik - geser)).rgb;
  if (g > 0.0) {
    vec3 tajam = vec3(
      texture(uTajam, diLatar(titik - geser * (1.0 - PISAH))).r,
      texture(uTajam, diLatar(titik - geser)).g,
      texture(uTajam, diLatar(titik - geser * (1.0 + PISAH))).b
    );
    warna = mix(warna, tajam, g);
  }

  // Warna kartu: lebih tipis di tepi, penuh di tengah, tanpa batas yang terlihat.
  float dalam = clamp(-d / max(uOptik.z, 0.001), 0.0, 1.0);
  float penuh = halus5(pow(dalam, PANGKAT_ISI));
  warna = mix(warna, uIsi.rgb, mix(uOptik.w, uIsi.a, penuh));

  // Cahaya dari kiri atas (CahayaKaca): kilau yang meluruh ke dalam di sisi yang
  // menghadapnya, dan satu garis tipis di tepi.
  float hadap = dot(n, uCahaya.xy);
  float depan = smoothstep(0.0, 1.0, hadap);
  float balik = smoothstep(0.0, 1.0, -hadap);
  float kilau = exp(min(d, 0.0) / uKilau.z) * depan * uKilau.w;
  warna = mix(warna, uTerang.rgb, kilau);
  if (uKeadaan.y > 0.5) {
    float letak = (d + uKilau.x) / uKilau.y;
    float garis = exp(-letak * letak) *
      (uCahaya.z + (1.0 - uCahaya.z) * depan + uCahaya.w * balik);
    warna = mix(warna, uTerang.rgb, garis * uTerang.a);
  }

  warna = mix(warna, uLapis.rgb, uLapis.a);

  if (uKeadaan.w > 0.5) {
    // Hijau = arah y apa adanya, biru = dibalik, merah = alas di luar latar.
    vec2 uv = (uLetak.xy + titik * uLetak.zw / uUkuran) / uLatar;
    float luar = step(1.0, uv.x) + step(1.0, uv.y) + step(uv.x, 0.0) +
      step(uv.y, 0.0);
    vec3 tanda = vec3(0.0, 1.0 - uKeadaan.z, uKeadaan.z);
    tanda = mix(tanda, vec3(1.0, 0.0, 0.0), min(luar, 1.0));
    warna = mix(warna, tanda, 0.6 * step(0.5, t));
  }
  fragColor = vec4(warna, 1.0) * uKeadaan.x;
}
