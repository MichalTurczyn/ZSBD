SET SERVEROUTPUT ON;

-- zadanie 1
DECLARE
    numer_max departments.department_id%TYPE;
    v_nowa_nazwa departments.department_name%TYPE := 'EDUCATION';
BEGIN
    SELECT MAX(department_id) 
    INTO numer_max 
    FROM departments;

    DBMS_OUTPUT.PUT_LINE('Maksymalny numer departamentu: ' || numer_max);

    INSERT INTO departments (department_id, department_name)
    VALUES (numer_max + 10, v_nowa_nazwa);
    
    COMMIT;
END;
/

-- zadanie 2
DECLARE
    numer_max departments.department_id%TYPE;
    v_nowa_nazwa departments.department_name%TYPE := 'EDUCATION';
    v_nowe_id departments.department_id%TYPE;
BEGIN
    SELECT MAX(department_id) 
    INTO numer_max 
    FROM departments;

    DBMS_OUTPUT.PUT_LINE('Maksymalny numer departamentu: ' || numer_max);

    v_nowe_id := numer_max + 10;

    INSERT INTO departments (department_id, department_name)
    VALUES (v_nowe_id, v_nowa_nazwa);

    UPDATE departments
    SET location_id = 3000
    WHERE department_id = v_nowe_id;

    COMMIT;
END;
/


-- zadanie 3
CREATE TABLE nowa (
    liczba VARCHAR2(10)
);

BEGIN
    FOR i IN 1..10 LOOP
        IF i != 4 AND i != 6 THEN
            INSERT INTO nowa VALUES (i);
        END IF;
    END LOOP;
    COMMIT;
END;
SELECT * FROM nowa;
/


-- zadanie 4
DECLARE
    v_kraj countries%ROWTYPE;
BEGIN
    SELECT * 
    INTO v_kraj
    FROM countries
    WHERE country_id = 'CA';

    DBMS_OUTPUT.PUT_LINE('Nazwa kraju: ' || v_kraj.country_name || ', Region ID: ' || v_kraj.region_id);
END;
/


-- zadanie 5
DECLARE
    v_job jobs%ROWTYPE;
    v_licznik NUMBER := 0;
BEGIN
    FOR v_job IN (SELECT * FROM jobs WHERE job_title LIKE '%Manager%') LOOP
        UPDATE jobs
        SET min_salary = v_job.min_salary * 1.05
        WHERE job_id = v_job.job_id;
        
        v_licznik := v_licznik + 1;
    END LOOP;
    
    DBMS_OUTPUT.PUT_LINE('Zaktualizowano: ' || v_licznik);
END;
/


-- cofnięcie zmian
ROLLBACK;



-- zadanie 6
DECLARE
    v_job jobs%ROWTYPE;
BEGIN
    SELECT * INTO v_job
    FROM jobs
    WHERE max_salary = (SELECT MAX(max_salary) FROM jobs);

    DBMS_OUTPUT.PUT_LINE(v_job.job_id || ' - ' || v_job.job_title || ' - ' || v_job.max_salary);
END;
/


-- zadanie 7
DECLARE
    CURSOR c_kraje(p_reg_id NUMBER) IS
        SELECT c.country_name,
               (SELECT COUNT(*) 
                FROM employees e
                JOIN departments d ON e.department_id = d.department_id
                JOIN locations l ON d.location_id = l.location_id
                WHERE l.country_id = c.country_id) AS ilu
        FROM countries c
        WHERE c.region_id = p_reg_id;
BEGIN
    FOR r IN c_kraje(1) LOOP
        DBMS_OUTPUT.PUT_LINE(r.country_name || ': ' || r.ilu);
    END LOOP;
END;
/


-- zadanie 8
DECLARE
    CURSOR c_emp IS
        SELECT salary, last_name 
        FROM employees 
        WHERE department_id = 50;
BEGIN
    FOR r IN c_emp LOOP
        IF r.salary > 3100 THEN
            DBMS_OUTPUT.PUT_LINE(r.last_name || ' nie dawać podwyżki');
        ELSE
            DBMS_OUTPUT.PUT_LINE(r.last_name || ' dać podwyżkę');
        END IF;
    END LOOP;
END;
/


-- zadanie 9
DECLARE
    CURSOR c_prac(p_od NUMBER, p_do NUMBER, p_litera VARCHAR2) IS
        SELECT salary, first_name, last_name
        FROM employees
        WHERE salary BETWEEN p_od AND p_do
          AND UPPER(first_name) LIKE '%' || UPPER(p_litera) || '%';
BEGIN
    DBMS_OUTPUT.PUT_LINE('--- 1000-5000 i litera A ---');
    FOR r IN c_prac(1000, 5000, 'a') LOOP
        DBMS_OUTPUT.PUT_LINE(r.first_name || ' ' || r.last_name || ' - ' || r.salary);
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('--- 5000-20000 i litera U ---');
    FOR r IN c_prac(5000, 20000, 'u') LOOP
        DBMS_OUTPUT.PUT_LINE(r.first_name || ' ' || r.last_name || ' - ' || r.salary);
    END LOOP;
END;
/


-- zadanie 10
CREATE TABLE statystyki_menedzerow (
    manager_id NUMBER,
    liczba_podwladnych NUMBER,
    roznica_pensji NUMBER
);

BEGIN
    INSERT INTO statystyki_menedzerow (manager_id, liczba_podwladnych, roznica_pensji)
    SELECT manager_id, 
           COUNT(*), 
           MAX(salary) - MIN(salary)
    FROM employees
    WHERE manager_id IS NOT NULL
    GROUP BY manager_id;
    
    COMMIT;
END;
/