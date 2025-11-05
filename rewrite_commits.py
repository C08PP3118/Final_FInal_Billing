from git_filter_repo import RepoFilter, FilterArgs

def rewrite_commit(commit, metadata):
    if commit.author_email in [b"avnish.23bc014@student.nitte.edu.in", b"AvnishRao1105@users.noreply.github.com"]:
        commit.author_name = b"Ethan"
        commit.author_email = b"ethanchrispereira@gmail.com"
    if commit.committer_email in [b"avnish.23bc014@student.nitte.edu.in", b"AvnishRao1105@users.noreply.github.com"]:
        commit.committer_name = b"Ethan"
        commit.committer_email = b"ethanchrispereira@gmail.com"

if __name__ == "__main__":
    args = FilterArgs()
    filter = RepoFilter(args, commit_callback=rewrite_commit)
    filter.run()
    