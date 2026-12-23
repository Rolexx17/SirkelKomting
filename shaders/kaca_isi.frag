#version 460 core

// 9-J17: alas kartu & tombol yang membelokkan latar halaman di belakangnya. Latar
// itu satu gambar yang sudah matang (GambarMatang), jadi shader ini membacanya
// sendiri sebagai tekstur: tanpa BackdropFilter, tanpa lapisan tambahan, dan tanpa
// membaca layar. Dipakai lewat Paint.shader (lib/shared/widgets/kaca_isi.dart);
// semua nilai optik, warna, dan cahaya dikirim dari sana. Hasilnya pekat.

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
uniform vec4 uTerang;     // garis tepi yang menghadap cahaya
uniform vec4 uRedup;      // garis tepi yang tidak menghadap cahaya
uniform vec4 uCahaya;     // arah datang cahaya (x, y), garis sisa, garis pantulan
uniform vec4 uKilau;      // lebar kilau, kuat kilau, letak gelap, kuat gelap
uniform vec4 uLapis;      // lapisan tekan di atas semuanya
uniform vec4 uKeadaan;    // hadir (0-1), gambar tepi (0/1), balik y (0/1),
                          // periksa (0 = tidak, 1 = warnai tepi, 2 = uji arah)

uniform sampler2D uTajam;   // latar seperti yang tampil di layar
uniform sampler2D uLembut;  // latar yang sama, diburamkan

out vec4 fragColor;

// Pisah warna: merah dibelokkan sedikit kurang, biru sedikit lebih.
const float PISAH = 0.14;

// Gambar tajam menggantikan yang lembut mulai dari sini ke arah tepi.
const float TAJAM = 1.5;

// Garis pantulan sejajar tepi di sisi yang menghadap cahaya: letaknya (bagian
// lebar tepi), setengah lebarnya, dan kuatnya.
const float LETAK_PANTULAN = 0.42;
const float LEBAR_PANTULAN = 1.6;
const float KUAT_PANTULAN = 0.18;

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

  // t: 1 tepat di tepi, 0 mulai lebar tepi ke arah dalam.
  float t = clamp(1.0 + d / max(uOptik.x, 1.0), 0.0, 1.0);
  vec2 geser = vec2(0.0);
  if (t > 0.0) {
    // Sama dengan kaca_cair.frag: permukaan melengkung (squircle), dan sinarnya
    // dibelokkan menurut hukum Snell (kaca 1,5).
    float s = clamp(1.0 - t, 0.001, 1.0);
    float a = 1.0 - s;
    float a3 = a * a * a;
    float h = pow(max(1.0 - a3 * a, 0.0), 0.25);
    float miring = a3 / max(h * h * h, 0.02);
    float masuk = atan(miring * 0.9);
    float bias = asin(sin(masuk) / 1.5);
    float porsi = clamp(tan(masuk - bias) / 0.62, 0.0, 1.0);
    geser = n * porsi * uOptik.y;
  }

  // Tengah lembut seperti di balik kaca es, tepi tajam dan tertekuk.
  float g = clamp(t * TAJAM, 0.0, 1.0);
  vec3 warna = texture(uLembut, diLatar(titik - geser)).rgb;
  if (g > 0.0) {
    vec3 tajam = vec3(
      texture(uTajam, diLatar(titik - geser * (1.0 - PISAH))).r,
      texture(uTajam, diLatar(titik - geser)).g,
      texture(uTajam, diLatar(titik - geser * (1.0 + PISAH))).b
    );
    warna = mix(warna, tajam, g);
  }

  // Warna kartu: tipis di tepi, penuh di tengah.
  float dalam = smoothstep(0.0, max(uOptik.z, 0.001), -d);
  warna = mix(warna, uIsi.rgb, mix(uOptik.w, uIsi.a, dalam));

  // Cahaya dari kiri atas: rumus yang sama dengan PelukisTepiCahaya.
  float hadap = dot(n, uCahaya.xy);
  float depan = max(hadap, 0.0) * max(hadap, 0.0);
  float balik = max(-hadap, 0.0) * max(-hadap, 0.0);
  float letak = d + LETAK_PANTULAN * uOptik.x;
  float pantulan = (1.0 - smoothstep(0.0, LEBAR_PANTULAN, abs(letak))) *
    depan * KUAT_PANTULAN;
  warna = mix(warna, uTerang.rgb, pantulan * uTerang.a);
  if (uKeadaan.y > 0.5) {
    float turun = clamp(1.0 + d / uKilau.x, 0.0, 1.0);
    float kilau = turun * turun * (depan + 0.5 * balik) * uKilau.y;
    float gelap = clamp(1.0 - abs(d + uKilau.z) * 0.5, 0.0, 1.0) *
      balik * uKilau.w;
    vec4 bayang = vec4(uTerang.rgb, uTerang.a * (uCahaya.z + uCahaya.w));
    vec4 garis = hadap > 0.0
      ? mix(uRedup, uTerang, clamp(depan, 0.0, 1.0))
      : mix(uRedup, bayang, clamp(balik, 0.0, 1.0));
    float diGaris = 1.0 - smoothstep(0.5, 1.0, abs(d + 0.5));
    warna = mix(warna, vec3(0.0), gelap);
    warna = mix(warna, uTerang.rgb, kilau * uTerang.a);
    warna = mix(warna, garis.rgb, garis.a * diGaris);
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
