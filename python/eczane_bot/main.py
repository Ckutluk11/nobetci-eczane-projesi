import requests  # requests:İnternetten veri çekmek için kullanılan bir kütüphanedir.
from bs4 import (
    BeautifulSoup,
    NavigableString,
)  # BeautifulSoup: HTML ve XML belgelerini ayrıştırmak için kullanılan bir kütüphanedir.
import json
import pyodbc  # Bu kütüphane,Python'ın SQL server ile konuşabilmesini sağlar.
from datetime import (
    datetime,
)  # Metin şeklindeki tarih ve saatleri Python datetime tiğine çevirmek için kullanılır.

from urllib.parse import urlparse, parse_qs 

conn = pyodbc.connect(
    "DRIVER={ODBC Driver 18 for SQL Server};"  # Python ile SQL Server arasındaki iletişimi sağlayacak sürücüyü seçer.Hanngi sürücüyü kullanayım?
    "SERVER=10.16.2.39;"  # Hangi sunucuya bağlanayım
    "DATABASE=SensorSql;"  # Hangi veritabanını açayım
    "UID=caner.kutluk;"  # Hangi kullanıcıyla giriş yapayım
    "PWD=Ck123456??;"  # Şifresi ne
    "TrustServerCertificate=yes;"
)

cursor = conn.cursor()

url = "https://www.beo.org.tr/nobetci-eczaneler"  # Nobetci eczaneler için URL

response = requests.get(
    url
)  # URL'ye GET isteği gönderilir ve yanıt response değişkenine atanır.
# Get isteği: İnternet üzerinden bir kaynağı almak için kullanılan HTTP isteği türüdür.


soup = BeautifulSoup(
    response.text, "html.parser"
)  # HTML içeriği BeautifulSoup nesnesine dönüştürülür.

eczaneler = soup.find_all(
    "h4", class_="red"
)  # HTML içeriğinde "h4" etiketi ve "red" sınıfına sahip tüm öğeler bulunur ve eczaneler değişkenine atanır.


if len(eczaneler) > 0:
    cursor.execute("DELETE FROM NobetciEczaneler")


eczane_listesi = []  # Eczane verilerini saklamak için boş bir liste oluşturulur.

# soup:İnternet sitesinin tüm HTML kodlarının düzenli bir şekilde hafızada tutulduğu değişken.
# h4:HTML etiketlerinden biridir. Başlıkları belirtmek için kullanılır.
# class_="red" : HTML etiketlerinin sınıfını belirtmek için kullanılır. Burada "red" sınıfına sahip h4 etiketleri seçilir.
# eczaneler: Nobetci eczanelerin isimlerini içeren bir liste.


for (
    eczane
) in (
    eczaneler
):  # Eczaneler listesi üzerinde döngü başlatılır. Her bir eczane için aşağıdaki işlemler yapılır.
    isim = eczane.find("strong").get_text(strip=True)
    # strip=True: Metin başındaki ve sonundaki boşlukları temizler.
    # find("strong"): HTML içeriğinde "strong" etiketi bulur.
    # get_text(): "strong" etiketinin içindeki metni alır.

    tam_metin = eczane.get_text(strip=True)
    # get_text(): HTML içeriğindeki metni alır.
    # strip=True: Metin başındaki ve sonundaki boşlukları temizler.
    
    
    ilce = tam_metin.split("-")[1].strip()
    # split("-"): Metni "-" karakterine göre böler ve son elemanı alır.
    # -1: Dizinin ikinci elemanını seçer.
    # .strip(): Metin başındaki ve sonundaki boşlukları temizler.

    bilgiler = eczane.find_next_sibling(
        "p"
    )  # Bu h4 etiketinin bir sonraki kardeş öğesi olan "p" etiketini bulur. Bu, eczanenin adres ve telefon bilgilerini içeren paragrafı temsil eder.
    # aynı seviyedeki diğer etiketleri bulmak için kullanılır.Aynı seviye demek,HTML'de aynı üst elementin içinde yan yana bulunan elemanlar demektir.Örneğin, bir h4 etiketi ile bir p etiketi aynı seviyededir. Bu durumda, h4 etiketinin bir sonraki kardeş öğesi olan p etiketini bulmak için find_next_sibling("p") kullanılır.

    adres_parcalari = []  # boş bir liste oluşturur.

    for parca in bilgiler.children:  # Bu parçaları birer birer dolaş.
        if isinstance(
            parca, NavigableString
        ):  # Eger parca değişkeni bir düz metinse,aşağıdakiler kodları çalıştır. HTML etiketlerini değil,sadece yazıları seç.
            # adres_parcalari.append(parca.strip())   #Parca yazıysa başındaki ve sonundaki boşlukları temizliyor(strip) ve listeye ekliyor(append)
            metin = parca.strip()

            if (
                metin and metin != "nöbetçidir."
            ):  # Metin boş değilse ve "nöbetçidir." değilse listeye ekle
                adres_parcalari.append(metin)  # metin değişkenini listenin sonuna ekle.

    adres = " ".join(adres_parcalari)

    nobet_etiketi = bilgiler.find(
        "span", class_="red"
    )  # bilgiler içindeki class="red" olan <span> etiketini bul.

    if nobet_etiketi:  # Bulundu mu ?
        nobet_gunu = nobet_etiketi.get_text(
            strip=True
        )  # <span> etiketini al. İçindeki yazıyı çıkar.Boşlukları temizle.Sonucu nobet_gunu değişkenine koy.
        baslangic_metni, bitis_metni = nobet_gunu.split("/")
        # nobet_gunu metnini "/" işaretinden ikiye böler.
        # Sol tarafı baslangic_metni,sağ tarafı bitis_metni değişkenine koyar
        baslangic_metni = (
            baslangic_metni.strip()
        )  # Tarih metinlerinin başındaki ve sonundaki gereksiz boşlukları temizler.
        bitis_metni = bitis_metni.strip()

        nobet_baslangic = datetime.strptime(baslangic_metni, "%d.%m.%Y %H:%M")
        # Tarih metinlerini datetime veri tipine çevirir.
        nobet_bitis = datetime.strptime(bitis_metni, "%d.%m.%Y %H:%M")

    telefon_etiketi = bilgiler.find(
        "a", href=lambda link: link and link.startswith("tel:")
    )  # Bilgiler değişkenindeki "a" etiketini bulur ve href özniteliği "tel:" ile başlayan bağlantıyı seçer. Bu, eczanenin telefon numarasını temsil eder.
    # lambda link: Bulduğun her "a" etiketinin href özniteliğini kontrol eder ve eğer "tel:" ile başlıyorsa True döner. Bu sayede telefon numarasını içeren bağlantıyı seçer.


    harita_etiketi = bilgiler.find(
        "a", href=lambda link: link and link.startswith("https://www.google.com/maps")
    )  # Bilgiler değişkenindeki "a" etiketini bulur ve href özniteliği "https://www.google.com/maps" ile başlayan bağlantıyı seçer. Bu, eczanenin harita konumunu temsil eder.
    harita_linki = harita_etiketi["href"]  # Bu satır, harita_etiketi değişkenindeki "href" özniteliğini alır ve harita_linki değişkenine atar. Bu, eczanenin Google Maps bağlantısını temsil eder.
    
    url_parcalari = urlparse(harita_linki)  #URLyi parçalara ayır.
    
    parametreler = parse_qs(url_parcalari.query) # URL'nin query(sorgu) kısmını al ve parametrelere ayır
    
    
    harita_konumu=parametreler.get("q", [""])[0]  #q parametresindeki koordinatı al

    telefon = telefon_etiketi.get_text(
        strip=True
    )  # Bu satır, telefon_etiketi değişkenindeki metni alır ve başındaki ve sonundaki boşlukları temizler. Bu, eczanenin telefon numarasını temsil eder.

    eczane_verisi = {
        "isim": isim,
        "adres": adres,
        "telefon": telefon,
        "ilce": ilce,
        "harita_konumu": harita_konumu,
        "nobet_baslangic": nobet_baslangic.strftime(
            "%d.%m.%Y %H:%M"
        ),  # datetime değerlerini JSON içinde kullanılabilecek metin formatına çevirir.
        "nobet_bitis": nobet_bitis.strftime(
            "%d.%m.%Y %H:%M"
        ),  # datetime değerlerini JSON içinde kullanılabilecek metin formatına çevirir.
    }

    eczane_listesi.append(
        eczane_verisi
    )  # Eczane verilerini eczane_listesi adlı listeye ekler. Bu liste, tüm nöbetçi eczanelerin bilgilerini içerecek şekilde güncellenir.
    # append: Mevcut bir listenin sonuna yeni bir öğe ekleyen bir metottur.

    sql = """
    INSERT INTO NobetciEczaneler
    (Name,Address,Phone,District,HaritaUrl,NobetBaslangic,NobetBitis)
    VALUES (?,?,?,?,?,?,?)
    """
    # ? işaretleri boş yer tutuculardır.Bu alanlara değer gelecek ama şu an ne olduğunu bilmiyorum.

    cursor.execute(
        sql,
        (  # cursor.execute(): sql değişkenindeki INSERT sorgusunu çalıştırır.
            # Parantez içindeki değişkenler, sql sorgusundaki ? işaretlerinin yerine
            # sırayla yerleştirilerek veriler SQL server'a gönderilir.
            isim,
            adres,
            telefon,
            ilce,
            harita_konumu,
            nobet_baslangic,
            nobet_bitis,
        ),
    )

conn.commit()  # Yaptığım bütün değişiklikleri artık kesin olarak kaydet.
cursor.close()  # SQL komutlarını çalıştıran cursor'ı kapatır.
conn.close()  # SQL Server ile olan bağlantıyı sonlandırır.


json_verisi = json.dumps(
    eczane_listesi, ensure_ascii=False, indent=4
)  # Eczane listesini JSON formatına dönüştürür. ensure_ascii=False, Türkçe karakterlerin doğru şekilde görüntülenmesini sağlar. indent=4, JSON verisini daha okunabilir hale getirir.
# Ensure_ascii=False: Türkçe karakterlerin doğru şekilde görüntülenmesini sağlar. Eğer True olursa, Türkçe karakterler Unicode formatında gösterilir.
# indent=4: JSON verisini daha okunabilir hale getirir. Her bir öğe 4 boşluk ile girintilenir. Bu, JSON verisinin hiyerarşik yapısını daha iyi anlamamıza yardımcı olur.


print(
    json_verisi
)  # JSON verisini ekrana yazdırır. Bu, tüm nöbetçi eczanelerin bilgilerini JSON formatında gösterir.