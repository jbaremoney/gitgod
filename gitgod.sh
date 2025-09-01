#!/bin/zsh

brew install gh

# details for first account
read -p "Enter your Github username as it appears on your main github account: " USERNAME1
read -p "Enter your first and last name as it appears on your main github account: " FIRST_LAST1
read -p "Enter the email associated with your main github account: " USER_EMAIL1

# details for second account
read -p "Enter your Github username as it appears on your main github account: " USERNAME2
read -p "Enter your first and last name as it appears on your second github account: " FIRST_LAST2
read -p "Enter the email associated with your second github account: " USER_EMAIL2

REPO_FULL="gitgod"

# making directory and initializing repo locally
mkdir "$REPO_FULL"
cd "$REPO_FULL"
git init

# making file, making change to file and committing change
touch dummy.txt
echo "Hello balls" >> dummy.txt
git add dummy.txt
git commit -m "initial commit"

# checking auth status, handling login
if ! gh auth status -h github.com &>/dev/null; then
  echo "⚠️ You are not logged into GitHub CLI."
  echo "   We'll run 'gh auth login' now... first select 'GitHub.com'."
  echo "   If unsure for the second option, choose HTTPS. Y for the 3rd question about credentials."
  gh auth login -h github.com || {
    echo "❌ GitHub login failed. Exiting."
    exit 1
  }
fi

# create public gh repo and push
gh repo create "$REPO_FULL" --public --source=. --remote=origin --push

# invite second account as collaborator (permission=push is enough for review requests)
echo "Inviting $USERNAME2 as collaborator to $REPO_FULL ..."
gh api -X PUT "/repos/{owner}/{repo}/collaborators/$USERNAME2" -f permission=push # gh auto fills in the {owner} and {repo} if in directory

echo
echo "An invitation has been sent to @$USERNAME2."
echo "They must accept it before you can request them as a reviewer (for YOLO)."
echo "Options to accept:"
echo "  1) Accept from the email link (easiest)"
echo "  2) Or, log in as @$USERNAME2 in a new terminal window and run:"
echo "     gh auth logout && gh auth login"
echo "     INV_ID=$(gh api /user/repository_invitations --jq 'max_by(.created_at).id')" #gets most recent invite
echo "     gh api -X PATCH \"/user/repository_invitations/\$INV_ID\""
echo
read -p "Press Enter AFTER @$USERNAME2 has accepted the invite to continue..."

# changing branches to set up pr
git branch feature/nothing
git checkout feature/nothing

# changing, committing with coauthor, pushing to branch
echo "still here balls" >> dummy.txt 
git commit -a -m "second commit" -m "Co-authored-by $FIRST_LAST1 <$USER_EMAIL1>" -m "Co-authored-by $FIRST_LAST2 <$USER_EMAIL2>"
git push -u origin feature/nothing

# creating pull request, with assigned reviewer that isn't main acct... REVIEWER MUST BE INVITED AND ACCEPT TO COLLAB ON REPO
gh pr create --base main --head feature/nothing --title "doing nothing" --body "nothinggg" --assignee @jbaremoneytest --reviewer @otschmoe

# merging into main since we're already on the right branch. now should have YOLO and pair extraordinaire
gh pr merge --squash
