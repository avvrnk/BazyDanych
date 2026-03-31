use BiuroPodrozy
go

create view Widok_Rezerwacji as 
select 
	IdRezerwacji,
	Uczestnik.PESEL,
	Imie,
	Nazwisko,
	DataRezerwacji,
	Kraj,
	Miasto,
	Adres,
	Standard as HotelStandard,
	StandardWyzywienia,
	CenaZaNoc
from Rezerwacja
	join Uczestnik  on Rezerwacja.FK_PESELUczestnika = Uczestnik.PESEL
	join Pokoj  on Rezerwacja.FK_IdPokoju = Pokoj.IdPokoju
	join Termin on Rezerwacja.FK_IdTerminu = Termin.IdTerminu
	join Wycieczka  on Termin.FK_IdWycieczki = Wycieczka.IdWycieczki
	join Osoba on Uczestnik.PESEL = Osoba.PESEL 
	join Hotel on Pokoj.FK_IdHotelu = Hotel.IdHotelu
	join Pakiet on Rezerwacja.FK_IdPakietu = Pakiet.IdPakietu;
	

go

/* ZnajdŸ pracownika z województwa mazowieckiego, który w lutym bie¿¹cego roku sprzeda³ najwiêcej wycieczek. */ 

select Pracownik.PESEL, Imie, Nazwisko, Wojewodztwo, count(IdRezerwacji) as SprzedaneRezerwacje 
	from Pracownik
		join Osoba on Pracownik.PESEL = Osoba.PESEL 
		join Rezerwacja on Pracownik.PESEl = Rezerwacja.FK_PESELPracownika
		join DzialSprzedazy on Pracownik.FK_IdDzialu = DzialSprzedazy.IdDzialu 
	where 
		MONTH(DataRezerwacji) = 2 and
		YEAR(DataRezerwacji) = 2024 and 
		Wojewodztwo = 'Zachodniopomorskie'
	group by Pracownik.PESEL, Imie, Nazwisko, Wojewodztwo
		




go

/* Podaj zestawienie klientów w przedziale wiekowym 45-60 lat, którzy zdecydowali siê wybraæ na wycieczkê zagraniczn¹. */ 

select Uczestnik.PESEL, Imie, Nazwisko 
	from Uczestnik
		join Osoba on Uczestnik.PESEL = Osoba.PESEL
		join Rezerwacja on Uczestnik.PESEL = Rezerwacja.FK_PESELUczestnika
		join Termin on Rezerwacja.FK_IdTerminu = Termin.IdTerminu
		join Wycieczka on Termin.FK_IdWycieczki = Wycieczka.IdWycieczki 
	where 
		Kraj != 'Polska' and
		Uczestnik.PESEL between '650101%' and '801231%' 
	group by Uczestnik.PESEL, Imie, Nazwisko
	order by Uczestnik.PESEL
	


go 

/*	Podaj 5 najlepiej op³acalnych miast (suma za noclegi wynios³a najwiêcej) do których odbywa³y siê wycieczki w pierwszej po³owie roku 2024 
	oraz oferowa³y standard wy¿ywienia "All Inclusive" lub "Pe³ne Wy¿ywienie" */ 

select top 5 Kraj, Miasto, StandardWyzywienia, (sum(DlugoscPobytu)*CenaZaNoc) as Suma
	from Widok_Rezerwacji 
		join Rezerwacja on Widok_Rezerwacji.IdRezerwacji = Rezerwacja.IdRezerwacji
		join Termin on Rezerwacja.FK_IdTerminu = Termin.IdTerminu
	where 
		month(DataWyjazdu) between 1 and 6 and 
		StandardWyzywienia in ('All Inclusive', 'Pe³ne Wy¿ywienie') 
	group by Kraj, Miasto, StandardWyzywienia, CenaZaNoc
	order by Suma desc, Kraj 

go

/* Podaj 3 hotele z ró¿nych krajów maj¹ce najwiêcej rezerwacji w ostatnich X latach */ 
	
select top 3 Kraj, Adres, lRezerwacji
	from (
		select Kraj, Adres, count(IdRezerwacji) as lRezerwacji, ROW_NUMBER() over (partition by Kraj order by count(IdRezerwacji) desc) as Pozycja
			from  Wycieczka
				join Termin on Wycieczka.IdWycieczki = Termin.FK_IdWycieczki
				join Rezerwacja on Termin.IdTerminu = Rezerwacja.FK_IdTerminu
				join Hotel on Wycieczka.IdWycieczki = Hotel.FK_IdWycieczki 
			where year(DataRezerwacji) >= year(GETDATE()) - 5
			group by Kraj, Adres
	) as NajlepszeHotele
	where Pozycja = 1 
	order by lRezerwacji desc


go

/* Podaj iloœæ rezerwacji, gdzie iloœæ dzieci wynosi³a >=1, a termin wyjazdów waha³ siê miêdzy 1.06, a 31.08 */

select count(*) as IloscRezerwacji
	from Rezerwacja
		join Termin 
			on Rezerwacja.FK_IdTerminu = Termin.IdTerminu
	where	
		IloscDzieci >= 1 
		and DATEPART(mm,DataWyjazdu) between 6 and 8 
		and DATEPART(dd,DataWyjazdu) between 1 and 31


go

/* Podaj pesel pracownika (aktualnie zatrudnionego) z ka¿dego dzia³u, który sprzeda³ najmniej rezerwacji */

select IdDzialu, PESEL, Imie, Nazwisko, IloscRezerwacji
	from (
		select Pracownik.PESEL, IdDzialu, Imie, Nazwisko, count(IdRezerwacji) as IloscRezerwacji, ROW_NUMBER() over (partition by IdDzialu order by count(IdRezerwacji)) as Pozycja
			from Pracownik 
				join DzialSprzedazy on Pracownik.FK_IdDzialu = DzialSprzedazy.IdDzialu 
				join Rezerwacja on Pracownik.PESEL = Rezerwacja.FK_PESELPracownika
				join Osoba on Pracownik.PESEL = Osoba.PESEL
			where AktualnyPracownik = 1 
			group by Pracownik.PESEL, IdDzialu, Imie, Nazwisko
	) as NajmniejSprzedanych 
	where Pozycja = 1
	order by IdDzialu


go

/* Jaki pracownik w dziale POWIAT wykona³ najwiêcej rezerwacji rodzinnych (2+1 lub wiêcej) dla wycieczek 3 kwartale roku ROK? */ 

select top 1 Pracownik.PESEL, Imie, Nazwisko, Count(IdRezerwacji) as IloscRezerwacji 
	from Rezerwacja 
		join Termin on Rezerwacja.FK_IdTerminu = Termin.IdTerminu 
		join Pracownik on Rezerwacja.FK_PESELPracownika = Pracownik.PESEL 
		join DzialSprzedazy on Pracownik.FK_IdDzialu = DzialSprzedazy.IdDzialu 
		join Osoba on Pracownik.PESEL = Osoba.PESEL
	where 
		IloscDoroslych >= 2 and 
		IloscDzieci >= 1 and 
		Powiat = 'Poznań' and 
		DATEPART(mm,DataWyjazdu) between 7 and 9 and 
		YEAR(DataWyjazdu) = '2024' 
	group by Pracownik.PESEL, Imie, Nazwisko


go

/* Jaki pilot spêdzi³ najwiêcej dni jako pilot wycieczki do najpopularniejszego kraju w zesz³ym roku (najwiêcej rezerwacji by³o wykonanych na wycieczki do tego kraju)? 
*/ 

select top 1 Pilot.PESEL, Imie, Nazwisko, sum(DlugoscPobytu) as IloscDni
	from Wycieczka 
		join Pilot on Wycieczka.FK_IdPilota = Pilot.PESEL
		join Termin on Wycieczka.IdWycieczki = Termin.FK_IdWycieczki
		join Rezerwacja on Termin.IdTerminu = Rezerwacja.FK_IdTerminu
		join Osoba on Pilot.PESEL = Osoba.PESEL
	where Kraj = (
			select top 1 Kraj
				from Wycieczka 
					join Termin on Wycieczka.IdWycieczki = Termin.FK_IdWycieczki
					join Rezerwacja on Termin.IdTerminu = Rezerwacja.FK_IdTerminu
			where 
				datepart(yy, DataWyjazdu) = 2024 
			group by Kraj 
			order by count(IdRezerwacji) desc
		) and datepart(yy, DataWyjazdu) = 2024 
	group by Pilot.PESEL, Kraj, Imie, Nazwisko
	order by IloscDni desc


go

/* Jakie przysz³e wycieczki pasuj¹ pod preferencje IMIÊ NAZWISKO na bazie poprzednich wycieczek w przedziale DATA – DATA (ulubiony kraj lub standard wycieczki) 
*/ 

select DataWyjazdu, Kraj, Miasto, Adres, Standard
	from Wycieczka 
		join Termin on Wycieczka.IdWycieczki = Termin.FK_IdWycieczki
		join Hotel on Wycieczka.IdWycieczki = Hotel.FK_IdWycieczki
	where Standard = (
		select top 1 HotelStandard
			from Widok_Rezerwacji
		where 
			Imie = 'Anna' and 
			Nazwisko = 'Nowak' and 
			DataWyjazdu >= '2024-01-01' and
			DataWyjazdu <= '2024-12-31' 
	) 
		