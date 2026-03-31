-- 1. Tworzenie tabeli Osoba
CREATE TABLE Osoba (
    PESEL CHAR(11) PRIMARY KEY,
    Imie VARCHAR(50) NOT NULL,
    Nazwisko VARCHAR(50) NOT NULL 
);

-- 2. Tworzenie tabeli Pilot
CREATE TABLE Pilot (
    PESEL CHAR(11) REFERENCES Osoba ON UPDATE CASCADE ON DELETE CASCADE PRIMARY KEY,
    Specjalizacja VARCHAR(50) NOT NULL,
    Jezyk VARCHAR(50) NOT NULL,
	
); 

-- 3. Tworzenie tabeli Uczestnik
CREATE TABLE Uczestnik(
    PESEL CHAR(11) REFERENCES Osoba ON UPDATE CASCADE ON DELETE CASCADE PRIMARY KEY,
    AdresEmail VARCHAR(100) NOT NULL,
    NumerTelefonu VARCHAR(15) NOT NULL
);

-- 4. Tworzenie tabeli DzialSprzedazy
CREATE TABLE DzialSprzedazy (
    IdDzialu INT PRIMARY KEY,
    Wojewodztwo VARCHAR(50) NOT NULL,
    Powiat VARCHAR(50) NOT NULL
);

-- 5. Tworzenie tabeli Pracownik
CREATE TABLE Pracownik (
    PESEL CHAR(11) REFERENCES Osoba ON UPDATE CASCADE ON DELETE CASCADE PRIMARY KEY,
    Stanowisko VARCHAR(50) NOT NULL,
    DataZatrudnienia DATE NOT NULL,
    AktualnyPracownik BIT NOT NULL,
    IdDzialu INT NOT NULL REFERENCES DzialSprzedazy
);

-- 6. Tworzenie tabeli Wycieczka
CREATE TABLE Wycieczka (
    IdWycieczki INT PRIMARY KEY,
    Kraj VARCHAR(50) NOT NULL,
    Miasto VARCHAR(50) NOT NULL,
    IdPilota CHAR(11) REFERENCES Pilot
);

-- 7. Tworzenie tabeli Termin
CREATE TABLE Termin (
    IdTerminu INT PRIMARY KEY,
    DataWyjazdu DATE NOT NULL,
    DlugoscPobytu INT NOT NULL,
    IdWycieczki INT NOT NULL REFERENCES Wycieczka
);

-- 8. Tworzenie tabeli Hotel
CREATE TABLE Hotel (
    IdHotelu INT PRIMARY KEY,
    Standard VARCHAR(50) NOT NULL,
    Adres VARCHAR(100) NOT NULL,
    IdWycieczki INT NOT NULL REFERENCES Wycieczka
);

-- 9. Tworzenie tabeli Pakiet
CREATE TABLE Pakiet (
    IdPakietu INT PRIMARY KEY,
    StandardWyzywienia VARCHAR(50) NOT NULL,
    IdHotelu INT NOT NULL REFERENCES Hotel
);

-- 10. Tworzenie tabeli Pokoj
CREATE TABLE Pokoj (
    IdPokoju INT PRIMARY KEY,
    IloscOsob INT NOT NULL,
    Pietro INT NOT NULL,
    CenaZaNoc DECIMAL(10, 2) NOT NULL CHECK (CenaZaNoc > 10),
    IdHotelu INT NOT NULL REFERENCES Hotel
);

-- 11. Tworzenie tabeli Rezerwacja
CREATE TABLE Rezerwacja (
    IdRezerwacji INT PRIMARY KEY,
    DataRezerwacji DATE NOT NULL,
    IloscDoroslych INT NOT NULL,
    IloscDzieci INT NOT NULL,
    PESELUczestnika CHAR(11) NOT NULL REFERENCES Uczestnik ON UPDATE CASCADE ON DELETE CASCADE,
    IdTerminu INT NOT NULL REFERENCES Termin,
    IdPokoju INT NOT NULL REFERENCES Pokoj,
	IdPakietu INT NOT NULL REFERENCES Pakiet,
    PESELPracownika CHAR(11) NOT NULL REFERENCES Pracownik
);


