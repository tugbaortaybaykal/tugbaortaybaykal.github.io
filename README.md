# Akademik site — Tuğba Ortay Baykal

Quarto ile kurulmuş statik bir site. Kaynak dosyalar Markdown, çıktı `docs/`
klasörüne yazılıyor ve GitHub Pages doğrudan o klasörü yayınlıyor. Ne bir
sunucu, ne bir veritabanı, ne de bozulabilecek bir CI adımı var.

## Günlük kullanım

Bir makalenin durumu değiştiğinde (submitted → R&R → accepted) **tek bir dosyayı**
düzenlersiniz:

```
publications.yml
```

Sonra tek komut:

```bash
./publish.sh "gold makalesi yayımlandı"
```

Bu komut siteyi derler, commit eder ve GitHub'a gönderir. Site bir iki dakika
içinde güncellenir. Yayın listesi hem ana sayfadaki "Selected work" bloğunda hem
de Research sayfasında aynı dosyadan üretildiği için ikisi asla birbirinden
ayrı düşemez.

Sadece yerelde görmek isterseniz:

```bash
~/.local/bin/quarto preview
```

## Dosyalar

| Dosya | Ne işe yarar |
|---|---|
| `publications.yml` | **Yayın listesinin tek doğruluk kaynağı.** Normalde sadece burayı düzenlersiniz. |
| `_pubs.R` | `publications.yml`'i HTML'e çeviren kod. Açıklama kuralları (hangi durumda dergi adı yazılır) burada. |
| `index.qmd` | Ana sayfa: tanıtım metni, seçilmiş çalışmalar, iletişim. |
| `research.qmd` | Tüm yayınlar. İçeriği yok, listeyi `publications.yml`'den üretiyor. |
| `data-code.qmd` | Veri setleri ve yöntem altyapısı. |
| `cv.qmd` | CV. Hem sayfayı hem indirilebilir PDF'i **aynı kaynaktan** üretir. |
| `theme.scss` | Görünüm: serif, lacivert, ince çizgiler, kutusuz. |
| `_quarto.yml` | Site ayarları, menü, alt bilgi. |
| `docs/` | Derlenmiş çıktı. Elle düzenlenmez, `publish.sh` üretir. |

## Yayın durumu kuralları (önemli)

`publications.yml` içindeki `status` alanı, o makalenin sitede nasıl
görüneceğini belirler:

| status | Sitede nasıl görünür |
|---|---|
| `published` | Tam künye, dergi adı, DOI |
| `forthcoming` | Dergi adı ve "accepted, in production" gibi bir not |
| `randr` | "Revise and resubmit, *Dergi*" (olumlu sinyaldir, yazılır) |
| `review` | Sadece "Working paper, under review". **Dergi adı yazılmaz.** |
| `wip` | "Work in progress" |

Değerlendirmedeki makalenin dergi adının yazılmaması iktisat alanındaki
yerleşik normdur: dergi adı zaman içinde değişirse okuyan kişi ret geçmişini
okur. Aynı sebeple **dergi adı bu depoda hiçbir yerde tutulmaz**; GitHub Pages
ücretsiz hesapta depoyu herkese açık olmaya zorladığı için, sayfada gizleyip
depoda saklamak bilgiyi arka kapıdan sızdırırdı. O eşleşmenin tek adresi
`makaleler/Submission_Tracker_Baykal.xlsx`.

## İlk kurulum (bir kez)

Depo yerelde hazır, ilk commit'ler atılmış ve `origin` tanımlı. Geriye üç adım
kalıyor:

1. GitHub'da `tugbaortaybaykal.github.io` adında **public** bir depo oluşturun.
   Hiçbir kutuyu işaretlemeyin, README veya .gitignore eklemeyin, tamamen boş
   olsun.
2. Bu klasörde tek komut:

   ```bash
   git push -u origin main
   ```

   Kullanıcı adı ve şifre sorarsa, şifre yerine GitHub'dan alacağınız bir
   *personal access token* girilir (Settings → Developer settings → Personal
   access tokens → Tokens (classic) → Generate new token → `repo` yetkisi).
3. GitHub'da depo → **Settings → Pages**: "Source" olarak *Deploy from a branch*,
   branch `main`, klasör `/docs` seçin ve kaydedin.

Bir iki dakika sonra site `https://tugbaortaybaykal.github.io` adresinde açılır.
Bundan sonrası tek komut: `./publish.sh "not"`.

## Kendi alan adını bağlamak

1. Alan adını alın (Cloudflare Registrar, Namecheap, Porkbun; yıllık 10-15 USD).
2. Bu klasörde `CNAME` adında bir dosya oluşturun, içinde **tek satır** olsun:

   ```
   www.alanadiniz.com
   ```

3. Alan adı sağlayıcınızın DNS panelinde şu kayıtları girin:

   | Tip | İsim | Değer |
   |---|---|---|
   | CNAME | `www` | `tugbaortaybaykal.github.io` |
   | A | `@` | `185.199.108.153` |
   | A | `@` | `185.199.109.153` |
   | A | `@` | `185.199.110.153` |
   | A | `@` | `185.199.111.153` |

4. GitHub → Settings → Pages → "Custom domain" kutusuna alan adını yazın,
   ardından **Enforce HTTPS** kutusunu işaretleyin (sertifika birkaç dakikada
   hazır olur).
5. `_quarto.yml` içindeki `site-url` satırını yeni adrese göre güncelleyin.

Alan adı sizin olduğu için, ileride kurum değiştirdiğinizde link değişmez.

## Fotoğraf eklemek

Site şu an fotoğrafsız çalışıyor ve öyle de tamamlanmış görünüyor. Fotoğraf
eklemek isterseniz portreyi `files/portrait.jpg` olarak koyun ve `index.qmd`
içindeki yorum satırlarını açın:

```
::: {.hb-portrait}
![](files/portrait.jpg)
:::
```

Düzen iki sütuna kendiliğinden geçer, CSS'te hiçbir şey değiştirmeniz gerekmez
(`.hb-hero:has(.hb-portrait)` kuralı bunu hallediyor).

İyi bir portre için: düz ve sade bir duvarın önünde, pencereden gelen gündüz
ışığına dönük, omuz hizasından yukarısı, telefonun arka kamerası, portre modu
kapalı. Kare veya 4:5 dikey çekin. Dosyayı bana gönderirseniz kırpma ve ölçü
işini ben yaparım.

## Makale PDF'i eklemek

PDF'i `files/` içine koyun ve ilgili kaydın altına satır ekleyin:

```yaml
  pdf: "files/oil-price-cap.pdf"
```
