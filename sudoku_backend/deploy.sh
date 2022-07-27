pip list --format=freeze > requirements.txt
pushd ..
flutter build web --web-renderer canvaskit --release --no-source-maps --base-href '/app/'
popd
rsync -ra ../build/web/* app/
rsync -ra --delete --exclude={'db.sqlite3', '.git/*', '.mypy_cache/', '*.pyc', '*/__pycache__/*'} ./* vrescobar@s30.wservices.ch:~/sudoku
ssh s30.wservices.ch 'echo "assert not DEBUG" >> ~/sudoku/sudoku/settings.py'
ssh s30.wservices.ch '~/.virtualenvs/sudoku/bin/python ~/sudoku/manage.py collectstatic -l --noinput'
ssh s30.wservices.ch '~/.virtualenvs/sudoku/bin/python ~/sudoku/manage.py makemigrations'
ssh s30.wservices.ch "cp -v ~/sudoku.old/RUN ~/sudoku/"
ssh s30.wservices.ch "cp -v ~/sudoku.old/.envrc ~/sudoku/"
ssh s30.wservices.ch "direnv allow ~/sudoku"
ssh s30.wservices.ch "~/.virtualenvs/sudoku/bin/pip install -r ~/sudoku/requirements.txt"
ssh s30.wservices.ch "~/init/sudoku restart"