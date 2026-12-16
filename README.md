# HAFUMAN OS — Debian Tabanlı + Secure Boot Uyumlu ISO Oluşturucu

Bu paket, tanıdık **`apt`** komutlarını kullanan **Debian Bookworm** tabanı üzerine kurulu; **Secure Boot açıkken bile doğrudan açılabilen** (`shim-signed` + `grub-efi-amd64-signed`), özel **HAFUMAN** GRUB açılış menüsüne, siyah-beyaz **HAFUMAN** logosuna, cam efektli (Kvantum + Blur) KDE Plasma masaüstüne ve **Colloid** ikon setine sahip önyüklenebilir `.iso` dosyanı üretir.

## Seçenek 1: İş Yerindeki Windows PC'ye Hiçbir Program Kurmadan Bulutta Derleme (GitHub Actions)

1. GitHub'da ücretsiz yeni bir depo (repository) açın (örneğin `hafuman-os`).
2. Bu `.zip` içindeki `hafuman-os-builder` klasörünün **içindeki tüm dosya ve klasörleri** (`.github` klasörü dahil!) o depoya yükleyin.
3. GitHub'da **Actions** sekmesine girin -> **Build HAFUMAN OS ISO** -> **Run workflow** butonuna tıklayın.
4. ~15-20 dakika içinde derleme bitince sayfanın altındaki **Artifacts** bölümünden `hafuman-os-1.0-amd64-iso` dosyasını doğrudan bilgisayarınıza indirin. (ISO 1.8 GB'ı geçerse otomatik olarak 1.5 GB'lık parçalara bölünür; içindeki `NASIL_BIRLESTIRILIR.txt` tek satırda nasıl birleştireceğinizi gösterir.)

## Seçenek 2: Zorin OS Üzerinde Yerel Derleme

```bash
chmod +x build.sh
sudo ./build.sh
```
İşlem tamamlandığında **`hafuman-os-1.0-amd64.iso`** dosyanız oluşacaktır (~2.5 - 3.5 GB internet harcar).
