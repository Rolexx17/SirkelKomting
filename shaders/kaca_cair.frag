#version 460 core

// 9-J11: tepi kaca membelokkan gambar di belakangnya, seperti tepi lensa.
// 9-J13: optik kaca tebal (hukum Snell), tengah lembut & tepi tajam, nada warna,
// dan cahaya tepi. 9-J18: tepinya hanya satu garis cahaya tipis dan kilau yang
// meluruh ke dalam. 9-J16: permukaan besar (sheet, dialog, menu, Drawer, kartu
// tur, form): tepinya tetap bening & tertekuk, tengahnya buram & pekat, dan
// peralihannya selembut kaca_isi.frag. Dipakai lewat ImageFilter.shader
// (lib/shared/widgets/kaca_cair.dart); hanya berjalan di Impeller. Semua nilai
// optik, nada, dan cahaya dikirim dari sana.

#include <flutter/runtime_effect.glsl>

precision highp float;

// Diisi mesin: ukuran tekstur masukan. Wajib uniform float yang pertama.
uniform vec2 uUkuran;

// Diisi dari Dart. Letak & ukuran dalam piksel fisik; uKilau dalam piksel logis.
uniform vec4 uKotak;      // kaca di layar: kiri, atas, lebar, tinggi
uniform vec2 uLayar;      // ukuran layar; batas wajar ukuran tekstur
uniform vec4 uSudut;      // sudut kiri atas, kanan atas, kanan bawah, kiri bawah
uniform vec4 uOptik;      // lebar tepi melengkung, geseran terjauh, jari
                          // perataan, piksel fisik per piksel logis
uniform vec4 uNada;       // nada di tepi: rentang, angkat, kejenuhan; hadir (0-1)
uniform vec4 uTerang;     // warna cahaya, dan kuat garis tepinya
uniform vec4 uCahaya;     // arah datang cahaya (x, y), garis dasar, garis di sisi
                          // yang membelakangi cahaya
uniform vec4 uKilau;      // letak garis, lebar garis, lebar kilau, kuat kilau
uniform vec4 uTengah;     // nada di tengah: rentang, angkat, kejenuhan; jari
                          // perataan tengah yang terjauh (piksel fisik)
uniform vec4 uLembar;     // warna lapisan permukaan besar, dan kepekatannya di
                          // tengah; 0 = kaca cair biasa
uniform vec2 uPeralihan;  // sejauh ini dari tepi tengahnya penuh (piksel logis),
                          // porsi kepekatan lapisannya di tepi
uniform vec2 uUjung;      // ujung kanan & bawah kaca yang tidak terpotong layar
uniform float uKekuatan;  // 0 = tanpa pembelokan, 1 = penuh, > 1 = ditekan
uniform float uPeriksa;   // 1 = warnai tepi menurut cabang yang dipakai
uniform float uPisah;     // 1 = tepinya memisah warna, 0 = tidak (9-J21)

// Diisi mesin: gambar di belakang kaca. Wajib sampler yang pertama.
uniform sampler2D uGambar;

out vec4 fragColor;

// Selisih ukuran yang masih dianggap sama (pembulatan piksel).
const float SAMA = 3.0;

// Tekstur yang lebih besar dari sekian kali layar dianggap tidak dikenal.
const float BATAS_LAYAR = 1.25;

// Pisah warna: merah dibelokkan sedikit kurang, biru sedikit lebih.
const float PISAH = 0.11;

// Banyak titik perataan di tengah kaca, dan sudut di antara dua titiknya.
const int TITIK_RATA = 12;
const float SUDUT_RATA = 0.5235988;

// Perataan tengah permukaan besar: 3 cincin berisi 8 titik, tiap cincin diputar
// sepertiga jarak antartitiknya agar titiknya tidak berbaris.
const int CINCIN = 3;
const int TITIK_CINCIN = 8;
const float SUDUT_CINCIN = 0.7853982;
const float PUTAR_CINCIN = 0.2617994;

// Bentuk peralihan tepi ke tengah; sama dengan PANGKAT_ISI di kaca_isi.frag.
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
  // kaca yang terlihat): koordinatnya tetap koordinat layar. Ukuran lain berarti
  // letak kacanya tidak diketahui, jadi gambarnya tidak dibelokkan.
  vec2 bedaKaca = abs(uUkuran - uKotak.zw);
  vec2 sisa = uUkuran - uUjung;
  vec2 lebih = uUkuran - uLayar * BATAS_LAYAR;
  float seukuranKaca = max(bedaKaca.x, bedaKaca.y) <= SAMA ? 1.0 : 0.0;
  float menutupi = min(sisa.x, sisa.y) >= -SAMA ? 1.0 : 0.0;
  float wajar = max(lebih.x, lebih.y) <= 0.0 ? 1.0 : 0.0;
  float dariAsal = menutupi * wajar;
  float cocok = max(seukuranKaca, dariAsal);

  // Pojok kiri atas kaca di koordinat tekstur; semua titik sampel di bawah
  // memakai koordinat yang sama dengan [titik].
  vec2 pojok = uKotak.xy * (1.0 - seukuranKaca);
  vec2 setengah = uKotak.zw * 0.5;
  vec2 p = titik - pojok - setengah;
  float d = jarakTepi(p, setengah);

  // Titik sampel dijepit ke dalam kaca (setengah piksel dari tepinya).
  // Yang terpotong layar (form yang digulir) dijepit ke bagian yang terlihat.
  vec2 batasAwal = mix(vec2(0.0), max(pojok, vec2(0.0)) + vec2(0.5), cocok);
  vec2 batasAkhir = mix(uUkuran, uUjung - uKotak.xy + pojok - vec2(0.5), cocok);

  // Arah keluar dari tepi terdekat (gradien jaraknya).
  vec2 arah = vec2(
    jarakTepi(p + vec2(1.0, 0.0), setengah) -
      jarakTepi(p - vec2(1.0, 0.0), setengah),
    jarakTepi(p + vec2(0.0, 1.0), setengah) -
      jarakTepi(p - vec2(0.0, 1.0), setengah)
  );
  float panjang = length(arah);
  vec2 n = panjang > 0.001 ? arah / panjang : vec2(0.0);

  // t: 1 tepat di tepi, 0 mulai lebar tepi ke arah dalam.
  float t = clamp(1.0 + d / max(uOptik.x, 1.0), 0.0, 1.0);
  vec2 geser = vec2(0.0);
  if (t > 0.0) {
    // Permukaan kaca melengkung (squircle) di lebar tepi itu: makin ke tepi
    // makin miring, dan sinarnya dibelokkan menurut hukum Snell (kaca 1,5).
    float s = clamp(1.0 - t, 0.001, 1.0);
    float a = 1.0 - s;
    float a3 = a * a * a;
    float h = pow(max(1.0 - a3 * a, 0.0), 0.25);
    float miring = a3 / max(h * h * h, 0.02);
    float masuk = atan(miring * 0.9);
    float bias = asin(sin(masuk) / 1.5);
    float porsi = clamp(tan(masuk - bias) / 0.62, 0.0, 1.0);
    geser = n * porsi * uOptik.y * uKekuatan * cocok;
  }

  vec2 pusat = clamp(titik - geser, batasAwal, batasAkhir);
  vec4 asli = ambil(pusat);
  vec3 warna = asli.rgb;
  if (dot(geser, geser) > 0.0 && uPisah > 0.0) {
    warna.r = ambil(
      clamp(titik - geser * (1.0 - PISAH * uPisah), batasAwal, batasAkhir)
    ).r;
    warna.b = ambil(
      clamp(titik - geser * (1.0 + PISAH * uPisah), batasAwal, batasAkhir)
    ).b;
  }

  // Permukaan besar: 0 tepat di tepi, 1 di tengah. Letak kaca tidak diketahui:
  // seluruhnya bahan tengah.
  float penuh = 0.0;
  if (uLembar.a > 0.0) {
    float dalam = clamp(-d / (uOptik.w * uPeralihan.x), 0.0, 1.0);
    penuh = mix(1.0, halus5(pow(dalam, PANGKAT_ISI)), cocok);
  }

  // Tepi tajam, tengah lembut. Letak kaca tidak diketahui: rata seluruhnya.
  float rata = mix(1.0, 1.0 - clamp(t * 1.3, 0.0, 1.0), cocok);
  if (uLembar.a > 0.0) {
    if (penuh > 0.0) {
      vec3 jumlah = asli.rgb;
      for (int i = 0; i < CINCIN; i++) {
        float jari = uTengah.w * float(i + 1) / float(CINCIN);
        for (int j = 0; j < TITIK_CINCIN; j++) {
          float sudut = float(j) * SUDUT_CINCIN + float(i) * PUTAR_CINCIN;
          vec2 keliling = vec2(cos(sudut), sin(sudut)) * jari;
          jumlah += ambil(clamp(pusat + keliling, batasAwal, batasAkhir)).rgb;
        }
      }
      warna = mix(warna, jumlah / float(CINCIN * TITIK_CINCIN + 1), penuh);
    }
  } else if (rata > 0.0) {
    vec3 jumlah = asli.rgb;
    for (int i = 0; i < TITIK_RATA; i++) {
      float sudut = float(i) * SUDUT_RATA;
      vec2 keliling = vec2(cos(sudut), sin(sudut)) * uOptik.z;
      jumlah += ambil(clamp(pusat + keliling, batasAwal, batasAkhir)).rgb;
    }
    warna = mix(warna, jumlah / float(TITIK_RATA + 1), rata);
  }

  // Nada: rumus yang sama dengan NadaKaca.matriks.
  float hadir = uNada.w;
  vec3 nada = mix(uNada.xyz, uTengah.xyz, penuh);
  float rentang = mix(1.0, nada.x, hadir);
  float angkat = nada.y * hadir;
  float jenuh = mix(1.0, nada.z, hadir);
  float lum = dot(warna, vec3(0.2126, 0.7152, 0.0722));
  warna = clamp(
    warna * jenuh + vec3((rentang - jenuh) * lum + angkat * asli.a),
    vec3(0.0),
    vec3(1.0)
  );

  // Lapisan permukaan besar: sedikit lebih tipis di tepi, tanpa pita pucat.
  float lapis = uLembar.a * mix(uPeralihan.y, 1.0, penuh) * hadir;
  warna = mix(warna, uLembar.rgb, lapis);

  // Cahaya dari kiri atas (CahayaKaca): kilau yang meluruh ke dalam di sisi yang
  // menghadapnya, dan satu garis tipis di tepi.
  if (cocok > 0.5) {
    float hadap = dot(n, uCahaya.xy);
    float depan = smoothstep(0.0, 1.0, hadap);
    float balik = smoothstep(0.0, 1.0, -hadap);
    float dl = d / uOptik.w;
    float kilau = exp(min(dl, 0.0) / uKilau.z) * depan * uKilau.w;
    float letak = (dl + uKilau.x) / uKilau.y;
    float garis = exp(-letak * letak) *
      (uCahaya.z + (1.0 - uCahaya.z) * depan + uCahaya.w * balik);
    warna = mix(warna, uTerang.rgb, kilau * hadir);
    warna = mix(warna, uTerang.rgb, garis * uTerang.a * hadir);
  }

  if (uPeriksa > 0.5) {
    // Hijau = dari titik asal, biru = seukuran kaca, merah = tidak cocok.
    vec3 tanda = vec3(1.0 - cocok, dariAsal * (1.0 - seukuranKaca), seukuranKaca);
    // Tidak cocok: letak tepinya tidak diketahui, jadi seluruhnya diwarnai.
    float kuat = cocok > 0.5 ? step(0.5, t) : 1.0;
    warna = mix(warna, tanda, 0.6 * kuat);
  }
  fragColor = vec4(warna, asli.a);
}
