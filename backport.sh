git reset HEAD~1
rm ./backport.sh
git cherry-pick 05b63bbda702d67c1f4f54c59ea59e2535d55b15
echo 'Resolve conflicts and force push this branch.\n\nTo backport translations run: bin/i18n/merge-translations <release-branch>'
