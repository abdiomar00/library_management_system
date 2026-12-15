from datetime import datetime, timedelta
from mysql.connector import Error

try:
    from .config import connect
except ImportError:
    from config import connect


def search_books(term):
    sql = """SELECT book_id, title, authors, available_copies
             FROM v_book_catalog
             WHERE title LIKE %s OR authors LIKE %s
             ORDER BY title LIMIT %s OFFSET %s"""
    pattern = "%" + term + "%"
    with connect() as conn:
        with conn.cursor(dictionary=True) as cur:
            cur.execute(sql, (pattern, pattern, 20, 0))
            return cur.fetchall()

def add_member(first_name, last_name, email):
    sql = "INSERT INTO members(first_name,last_name,email) VALUES(%s,%s,%s)"
    with connect() as conn:
        with conn.cursor() as cur:
            cur.execute(sql, (first_name, last_name, email))
            conn.commit()
            return cur.lastrowid

def borrow_copy(copy_id, member_id, librarian_id=1):
    conn = connect()
    try:
        conn.start_transaction()
        cur = conn.cursor(dictionary=True)
        cur.execute("SELECT copy_status FROM book_copies WHERE copy_id=%s FOR UPDATE", (copy_id,))
        copy = cur.fetchone()
        if not copy or copy["copy_status"] != "available":
            raise ValueError("Copy does not exist or is not available.")
        cur.execute("SELECT status FROM members WHERE member_id=%s", (member_id,))
        member = cur.fetchone()
        if not member or member["status"] != "active":
            raise ValueError("Member does not exist or is not active.")
        cur.execute(
            "INSERT INTO loans(copy_id,member_id,librarian_id,due_at) VALUES(%s,%s,%s,%s)",
            (copy_id, member_id, librarian_id, datetime.now()+timedelta(days=14))
        )
        loan_id = cur.lastrowid
        cur.execute("UPDATE book_copies SET copy_status='loaned' WHERE copy_id=%s", (copy_id,))
        conn.commit()
        return loan_id
    except Exception:
        conn.rollback()
        raise
    finally:
        conn.close()

def return_loan(loan_id):
    conn = connect()
    try:
        conn.start_transaction()
        cur = conn.cursor(dictionary=True)
        cur.execute(
            "SELECT copy_id FROM loans WHERE loan_id=%s AND returned_at IS NULL FOR UPDATE",
            (loan_id,)
        )
        row = cur.fetchone()
        if not row:
            raise ValueError("Loan not found or already returned.")
        cur.execute("UPDATE loans SET returned_at=NOW() WHERE loan_id=%s", (loan_id,))
        cur.execute("UPDATE book_copies SET copy_status='available' WHERE copy_id=%s", (row["copy_id"],))
        conn.commit()
    except Exception:
        conn.rollback()
        raise
    finally:
        conn.close()

def overdue_loans():
    sql = """SELECT l.loan_id,m.first_name,m.last_name,b.title,l.due_at
             FROM loans l JOIN members m ON m.member_id=l.member_id
             JOIN book_copies cp ON cp.copy_id=l.copy_id
             JOIN books b ON b.book_id=cp.book_id
             WHERE l.returned_at IS NULL AND l.due_at<NOW()
             ORDER BY l.due_at"""
    with connect() as conn:
        with conn.cursor(dictionary=True) as cur:
            cur.execute(sql)
            return cur.fetchall()

def main():
    print("\nLIBRARY MANAGEMENT SYSTEM")
    print("1 Search books | 2 Add member | 3 Borrow copy | 4 Return loan | 5 Overdue | 0 Exit")
    while True:
        choice = input("Choose: ").strip()
        try:
            if choice == "1":
                for row in search_books(input("Title/author: ")): print(row)
            elif choice == "2":
                mid = add_member(input("First name: "), input("Last name: "), input("Email: "))
                print("Member created, ID:", mid)
            elif choice == "3":
                lid = borrow_copy(int(input("Copy ID: ")), int(input("Member ID: ")))
                print("Borrow successful. Loan ID:", lid)
            elif choice == "4":
                lid = int(input("Loan ID: "))
                return_loan(lid)
                print("Return successful. Loan ID:", lid)
            elif choice == "5":
                loans = overdue_loans()
                if loans:
                    for row in loans: print(row)
                else:
                    print("No overdue loans found.")
            elif choice == "0":
                break
            else:
                print("Unknown option.")
        except (ValueError, Error) as exc:
            print("Operation failed:", exc)

if __name__ == "__main__":
    main()
