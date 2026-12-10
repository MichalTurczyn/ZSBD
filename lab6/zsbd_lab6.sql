SET SERVEROUTPUT ON;

-- zadanie 1
CREATE OR REPLACE PROCEDURE dodaj_job(
    p_id jobs.job_id%TYPE,
    p_title jobs.job_title%TYPE
) IS
BEGIN
    INSERT INTO jobs (job_id, job_title)
    VALUES (p_id, p_title);
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        DBMS_OUTPUT.PUT_LINE('Błąd: Takie job_id już istnieje!');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Inny błąd: ' || SQLERRM);
END;
/

-- Testy:
BEGIN
    dodaj_job('TEST_1', 'Tester Oprogramowania');
    dodaj_job('TEST_1', 'Duplikat');
END;
/


-- zadanie 2
CREATE OR REPLACE PROCEDURE edytuj_job(
    p_id jobs.job_id%TYPE,
    p_title jobs.job_title%TYPE
) IS
    e_no_jobs_updated EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_no_jobs_updated, -20001);
BEGIN
    UPDATE jobs
    SET job_title = p_title
    WHERE job_id = p_id;

    IF SQL%ROWCOUNT = 0 THEN
        RAISE e_no_jobs_updated;
    END IF;
EXCEPTION
    WHEN e_no_jobs_updated THEN
        DBMS_OUTPUT.PUT_LINE('Błąd (' || SQLCODE || '): No Jobs updated');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Inny błąd: ' || SQLERRM);
END;
/

-- Testy:
BEGIN
    edytuj_job('TEST_1', 'Starszy Tester');
    edytuj_job('NIE_MA', 'Brak ID');
END;
/



-- zadanie 3
CREATE OR REPLACE PROCEDURE usun_job(
    p_id jobs.job_id%TYPE
) IS
    e_no_jobs_deleted EXCEPTION;
BEGIN
    DELETE FROM jobs
    WHERE job_id = p_id;

    IF SQL%ROWCOUNT = 0 THEN
        RAISE e_no_jobs_deleted;
    END IF;
EXCEPTION
    WHEN e_no_jobs_deleted THEN
        DBMS_OUTPUT.PUT_LINE('Błąd: No Jobs deleted');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Inny błąd: ' || SQLERRM);
END;
/

-- Testy:
BEGIN
    usun_job('TEST_1');
    usun_job('NIE_MA');
END;
/



-- zadanie 4
CREATE OR REPLACE PROCEDURE pobierz_pracownika(
    p_id IN employees.employee_id%TYPE,
    p_pensja OUT employees.salary%TYPE,
    p_nazwisko OUT employees.last_name%TYPE
) IS
BEGIN
    SELECT salary, last_name
    INTO p_pensja, p_nazwisko
    FROM employees
    WHERE employee_id = p_id;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Nie znaleziono pracownika o ID: ' || p_id);
END;
/

-- Test:
DECLARE
    v_pensja employees.salary%TYPE;
    v_nazwisko employees.last_name%TYPE;
BEGIN
    pobierz_pracownika(100, v_pensja, v_nazwisko);
    DBMS_OUTPUT.PUT_LINE('Nazwisko: ' || v_nazwisko || ', Pensja: ' || v_pensja);
END;
/


-- zadanie 5
CREATE OR REPLACE PROCEDURE dodaj_pracownika(
    p_salary     employees.salary%TYPE,
    p_first_name employees.first_name%TYPE    DEFAULT 'Jan',
    p_last_name  employees.last_name%TYPE     DEFAULT 'Kowalski',
    p_email      employees.email%TYPE         DEFAULT 'JKOWALSK',
    p_hire_date  employees.hire_date%TYPE     DEFAULT SYSDATE,
    p_job_id     employees.job_id%TYPE        DEFAULT 'IT_PROG',
    p_dept_id    employees.department_id%TYPE DEFAULT 60
) IS
    e_za_duza_pensja EXCEPTION;
BEGIN
    IF p_salary > 20000 THEN
        RAISE e_za_duza_pensja;
    END IF;

    INSERT INTO employees (employee_id, first_name, last_name, email, hire_date, job_id, salary, department_id)
    VALUES (employees_seq.NEXTVAL, p_first_name, p_last_name, p_email, p_hire_date, p_job_id, p_salary, p_dept_id);
EXCEPTION
    WHEN e_za_duza_pensja THEN
        DBMS_OUTPUT.PUT_LINE('Błąd: Wynagrodzenie nie może przekraczać 20000!');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Inny błąd: ' || SQLERRM);
END;
/

-- Testy:
BEGIN
    dodaj_pracownika(5000);
    dodaj_pracownika(25000);
END;
/


-- zadanie 6
CREATE OR REPLACE PROCEDURE srednia_managera(
    p_manager_id IN employees.manager_id%TYPE,
    p_srednia    OUT NUMBER
) IS
BEGIN
    SELECT AVG(salary)
    INTO p_srednia
    FROM employees
    WHERE manager_id = p_manager_id;
END;
/

-- Test:
DECLARE
    v_sr NUMBER;
BEGIN
    srednia_managera(100, v_sr);
    DBMS_OUTPUT.PUT_LINE('Średnia pensja podwładnych: ' || ROUND(v_sr, 2));
END;
/


-- zadanie 7
CREATE OR REPLACE PROCEDURE podwyzka_w_dziale(
    p_dept_id employees.department_id%TYPE,
    p_procent NUMBER
) IS
    v_ile_dzialow NUMBER;
    v_nowa_pensja NUMBER;
    e_brak_dzialu EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_brak_dzialu, -2291);
BEGIN
    SELECT COUNT(*) INTO v_ile_dzialow FROM departments WHERE department_id = p_dept_id;
    IF v_ile_dzialow = 0 THEN
        RAISE e_brak_dzialu;
    END IF;

    FOR r IN (
        SELECT e.employee_id, e.last_name, e.salary, j.min_salary, j.max_salary
        FROM employees e
        JOIN jobs j ON e.job_id = j.job_id
        WHERE e.department_id = p_dept_id
    ) LOOP
        v_nowa_pensja := r.salary * (1 + p_procent / 100);

        IF v_nowa_pensja BETWEEN r.min_salary AND r.max_salary THEN
            UPDATE employees SET salary = v_nowa_pensja WHERE employee_id = r.employee_id;
        ELSE
            DBMS_OUTPUT.PUT_LINE('Pominięto ' || r.last_name || ' - poza widełkami (' || r.min_salary || '-' || r.max_salary || ')');
        END IF;
    END LOOP;
EXCEPTION
    WHEN e_brak_dzialu THEN
        DBMS_OUTPUT.PUT_LINE('Błąd (ORA-02291): Departament o ID ' || p_dept_id || ' nie istnieje!');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Inny błąd: ' || SQLERRM);
END;
/

-- Test:
BEGIN
    podwyzka_w_dziale(60, 5);
    podwyzka_w_dziale(9999, 5);
END;
/


-- zadanie 8
CREATE OR REPLACE PROCEDURE przenies_pracownika(
    p_emp_id      employees.employee_id%TYPE,
    p_new_dept_id employees.department_id%TYPE
) IS
    v_ile_dzialow NUMBER;
    e_brak_pracownika EXCEPTION;
BEGIN
    SELECT COUNT(*) INTO v_ile_dzialow FROM departments WHERE department_id = p_new_dept_id;
    IF v_ile_dzialow = 0 THEN
        DBMS_OUTPUT.PUT_LINE('Błąd: Nowy departament nie istnieje!');
        RETURN;
    END IF;

    UPDATE employees
    SET department_id = p_new_dept_id
    WHERE employee_id = p_emp_id;

    IF SQL%ROWCOUNT = 0 THEN
        RAISE e_brak_pracownika;
    END IF;
EXCEPTION
    WHEN e_brak_pracownika THEN
        DBMS_OUTPUT.PUT_LINE('Błąd: Pracownik o ID ' || p_emp_id || ' nie istnieje!');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Inny błąd: ' || SQLERRM);
END;
/

-- Test:
BEGIN
    przenies_pracownika(105, 50);
    przenies_pracownika(9999, 50);
END;
/


-- zadanie 9
CREATE OR REPLACE PROCEDURE usun_departament(
    p_dept_id departments.department_id%TYPE
) IS
    v_ile_prac NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_ile_prac
    FROM employees
    WHERE department_id = p_dept_id;

    IF v_ile_prac > 0 THEN
        DBMS_OUTPUT.PUT_LINE('Nie można usunąć - departament ma przypisanych pracowników (' || v_ile_prac || ').');
    ELSE
        DELETE FROM departments WHERE department_id = p_dept_id;
        DBMS_OUTPUT.PUT_LINE('Usunięto departament o ID: ' || p_dept_id);
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Wystąpił błąd: ' || SQLERRM);
END;
/

-- Test:
BEGIN
    usun_departament(50);
    usun_departament(270);
END;
/