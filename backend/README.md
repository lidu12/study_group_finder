# Study Group Finder backend

Use Python 3.13. Run these commands from the repository root,
the folder that contains both `lib` and `backend`.

## Windows PowerShell

```powershell
python -m venv backend\.venv
.\backend\.venv\Scripts\python.exe -m pip install -r backend\requirements.txt
.\backend\.venv\Scripts\python.exe -m unittest discover -s backend\tests -v
.\backend\.venv\Scripts\python.exe -m uvicorn backend.main:app --host 127.0.0.1 --port 8000
```

## macOS or Linux

```bash
python3 -m venv backend/.venv
./backend/.venv/bin/python -m pip install -r backend/requirements.txt
./backend/.venv/bin/python -m unittest discover -s backend/tests -v
./backend/.venv/bin/python -m uvicorn backend.main:app --host 127.0.0.1 --port 8000
```

## Try the API

- Open http://127.0.0.1:8000/docs for the API documentation.
- Open http://127.0.0.1:8000/groups to see all four sample groups.
- Open http://127.0.0.1:8000/groups?course_code=SEng3112 to see one group.
- Open http://127.0.0.1:8000/groups?course_code=CS3202 to see an empty list.

The server uses sample data and requires no API key, account,
or database.

Press Ctrl+C in the server terminal to stop it.