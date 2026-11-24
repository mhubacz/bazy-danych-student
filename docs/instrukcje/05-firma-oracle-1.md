# Laboratorium 5/6 — Baza „Firma handlowa” — część I

**System bazodanowy:** Oracle · **Baza:** Firma handlowa

**Cel:** Warunki złożone, przedziały, daty i pierwsze złączenia.

**Połączenie:** host: localhost · port: 1521 · Service name: FREEPDB1 · użytkownik: student · hasło: student

## Czynności wstępne

1. *Na własnym komputerze:* wyłącz bazy z poprzednich zajęć (`~/bazy-danych-student/lab down`) — wszystkie laboratoria używają tych samych portów. Jeśli `docker compose up` zgłosi zajęty port, sprawdź `docker ps` i zatrzymaj kontener, który go zajmuje (`docker stop nazwa`).
2. Przejdź do katalogu laboratorium: `cd ~/bazy-danych-student/labs/05-firma-oracle-1`.

## Przygotowanie bazy

Uruchom bazę. Pierwszy start trwa kilka minut — Oracle inicjalizuje się, a skrypt `init/01_firma.sql` ładuje dane ze skryptu `bdemobld.sql`:

```bash
docker compose up -d
docker compose logs -f oracle
```

> Gdy w logach pojawi się `DATABASE IS READY TO USE!`, zakończ podgląd (Ctrl+C) i połącz się w **SQL Developer** (*New Connection*: `localhost`, `1521`, **Service name** `FREEPDB1`, `student`/`student`). Błędy `ORA-00942` na początku ładowania (instrukcje DROP nieistniejących tabel) są normalne. Laboratorium 6/6 kontynuuje tę samą bazę.

## Zadania

1. Wprowadź do tabeli `CUSTOMER` nowy wpis, podając w kolumnie `NAME` swoje imię i nazwisko. Pozostałe dane wg własnego uznania. Na koniec zatwierdź zmianę: `COMMIT;`.

   **Podpowiedź:**

   `CUSTOMER_ID` jest nadawany automatycznie — pomiń tę kolumnę. Pozostałe kolumny mają ograniczenia; ich naruszenie kończy się błędem:

   ```sql
   INSERT INTO customer (name, address, city, state, zip_code, salesperson_id, credit_limit)
   VALUES ('JAN KOWALSKI', 'UL. POZNANSKA 2', 'RZESZOW', 'PL', '35959', 7499, 6000);
   ```

   | Kolumna | Wymaganie | Błąd po naruszeniu |
   |---|---|---|
   | `SALESPERSON_ID` | obowiązkowa; identyfikator istniejącego pracownika (np. `SELECT employee_id, last_name FROM employee`) | ORA-02290 / ORA-02291 |
   | `STATE` | dokładnie 2 wielkie litery, np. `'PL'` | ORA-02290 / ORA-12899 |
   | `ZIP_CODE` | 5 lub 9 znaków, bez myślnika, np. `'35959'` | ORA-02290 |
   | `AREA_CODE`, `PHONE_NUMBER` | liczby: najwyżej 3 i 7 cyfr | ORA-01438 |
   | `NAME`, `ADDRESS`, `CITY` | najwyżej 45 / 40 / 30 bajtów (polska litera zajmuje 2 bajty) | ORA-12899 |

2. Napisz polecenie SQL zwracające nazwisko, imię i pensję pracowników (`EMPLOYEE`), którzy otrzymują prowizję większą niż 900 lub mniejszą niż 500.
3. Napisz polecenie SQL zwracające wyroby (nazwa) wraz z ceną minimalną i cennikową (`PRODUCT`, `PRICE`), w których opisie występuje słowo „TENNIS”, a nie ma słowa „BALL”.
4. Napisz polecenie SQL zwracające klientów z miast „DALLAS” i „NEW YORK”, których limit kredytowy przekracza 10000.
5. Napisz polecenie SQL zwracające nazwiska i imiona pracowników pracujących na etatach „STAFF” lub „SALESPERSON” (tabela `JOBS`), zatrudnionych po 1 kwietnia 1985.
6. Napisz polecenie SQL zwracające nazwisko, imię i pensję pracowników, których podwójna prowizja jest większa od pensji i zostali zatrudnieni po 1 maja 1985.
7. Napisz polecenie SQL zwracające zamówienia (identyfikator, data, wartość) z tabeli `SALES_ORDER`, których wartość przekracza 1000.
8. Wprowadź do tabeli `EMPLOYEE` nowy wpis, podając swoje imię i nazwisko. Pozostałe dane wg własnego uznania. Na koniec zatwierdź zmianę: `COMMIT;`.

   **Podpowiedź:**

   `EMPLOYEE_ID` jest nadawany automatycznie — pomiń tę kolumnę. Wartości w pozostałych kolumnach muszą pasować do istniejących danych:

   | Kolumna | Wymaganie | Błąd po naruszeniu |
   |---|---|---|
   | `DEPARTMENT_ID` | obowiązkowa; istniejący dział (`SELECT * FROM department`) | ORA-02290 / ORA-02291 |
   | `JOB_ID` | istniejący etat (`SELECT * FROM jobs`) | ORA-02291 |
   | `MANAGER_ID` | istniejący pracownik albo `NULL` | ORA-02291 |
   | `LAST_NAME`, `FIRST_NAME` | najwyżej 15 bajtów (polska litera zajmuje 2 bajty) | ORA-12899 |
   | `MIDDLE_INITIAL` | 1 bajt — litera bez polskich znaków albo pominięta kolumna | ORA-12899 |
   | `HIRE_DATE` | data jako `DATE '2025-10-01'` lub `SYSDATE`, nie zwykły napis | ORA-01861 |

9. Napisz polecenie SQL zwracające identyfikatory zamówień sprzed 2 kwietnia 1990, których wartość przekracza 1000.
10. Napisz polecenie SQL zwracające nazwisko, imię i pensję pracowników zatrudnionych po 31 marca 1985, którzy otrzymują prowizję.
11. Napisz polecenie SQL zwracające klientów i ich sprzedawców z limitem kredytowym powyżej 5000 (nazwa, adres, limit, nazwisko i imię pracownika — sprzedawcy).
12. Napisz polecenie SQL zwracające nazwisko, imię i pensję pracowników, których pensja mieści się w przedziale 2000–3000.
13. Napisz polecenie SQL zwracające zamówienia (identyfikator zamówienia, data jego złożenia, nazwa klienta) dla zamówień o wartości powyżej 200.

## Uwagi

Dane tekstowe w tej bazie są zapisane **wielkimi literami**, a Oracle przy porównaniu rozróżnia wielkość liter: `city = 'DALLAS'` znajdzie klientów, `city = 'Dallas'` — nie. Daty zapisuj jako `DATE '1985-04-01'`. Imię i nazwisko łączysz operatorem `||`. Zapytanie bez tabeli zapisuje się w Oracle tradycyjnie z `FROM dual` (od wersji 23ai `FROM` można pominąć). W SQL Developer auto-commit jest domyślnie **wyłączony**: po `INSERT`, `UPDATE` i `DELETE` wykonaj `COMMIT;` (lub **F11**), inaczej zmiany widzi tylko Twoja sesja.


## Koniec zajęć

1. **Wyślij sprawozdanie.** Wygeneruj sprawozdanie (PDF) i prześlij je na [sprawozdania.kia.prz.edu.pl](https://sprawozdania.kia.prz.edu.pl). Odpowiedzi są zapisane tylko w tej przeglądarce.
2. **Wyłącz maszynę wirtualną.** Na kolejnych zajęciach zostanie przywrócona migawka `Czysta` — sprzątać nie trzeba, ale nic niewysłanego nie przetrwa.
3. *Pracujesz na własnym komputerze?* `./lab down` zatrzymuje bazy (dane zostają na kolejne zajęcia), a `./lab clean` usuwa kontenery i dane laboratoriów (obrazy zostają). Na Windows bez Git Bash: `docker compose down` w katalogu laboratorium.

