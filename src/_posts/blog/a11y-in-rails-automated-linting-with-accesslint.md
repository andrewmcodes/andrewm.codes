---
title: "A11Y in Rails: Automated Linting with AccessLint\U0001F389"
description: "Add automated accessibility (a11y) linting to a Ruby on Rails app with AccessLint, which flags issues on every pull request before they ship."
urls:
  dev_to: https://dev.to/andrewmcodes/a11y-in-rails-automated-linting-with-accesslint-1618
tags:
  - rails
  - a11y
  - beginners
date: 2020-03-12 07:41:04.000000000 Z
last_modified_at: 2022-01-29 17:01:41.501000000 Z
categories:
  - tutorials
---

## AccessLint

According to their documentation, [AccessLint] is:

> AccessLint brings automated web accessibility testing into your development workflow. When a pull request is opened, AccessLint reviews the changes and comments with any new accessibility issues, giving you quick, timely, and targeted feedback, before code goes live.

We will be creating a demo app to showcase how to utilize AccessLint on your projects. The completed code can be found [here.]

### Setup

Let's create a new Rails app and `cd` into it:

```sh
rails new access_lint_demo
cd access_lint_demo
```

Install dependencies:

```sh
bundle install
yarn install
```

And setup the database:

```sh
bin/rails db:setup
```

Now, let's start the Rails server:

```shell
rails s
```

If you want to run the `webpack-dev-server`, run this in another tab:

```shell
bin/webpack-dev-server
```

If you navigate to `localhost:3000` in your browser, you should see the Rails welcome page:

![Rails 6 default welcome page reading “Yay! You’re on Rails!”][rails_welcome_page]

### Create Repository

Open GitHub and create a new repository. I named mine `access_lint_demo`.

Open your command line again and let's upstream our code.

```sh
git add .
git commit -m "first commit"
git remote add origin https://github.com/YOUR_USERNAME/access_lint_demo.git
git push -u origin master
```

Your code should now be online in your repo.

### Configure AccessLint

Navigate to [AccessLint] in your browser, and click `Sign in with Github`:

![AccessLint home page with the “Sign in with GitHub” button highlighted][access_lint_home_page]

After you authenticate with GitHub, you should be redirected back to the AccessLint setup page. Click `Set up a new installation`:

![AccessLint showing no active installations, with “Set up a new installation” highlighted][access_lint_setup]

You should get redirected to the AccessLint app on the GitHub Marketplace. Click `Open Source` under the `Pricing and setup` header, and then `Install it for free`:

![AccessLint on GitHub Marketplace with the free Open Source plan and “Install it for free” highlighted][github_marketplace]

Choose whether you want to install the AccessLint app for all your repos or specifically select your demo repo, and accept the permissions.

AccessLint should now be installed!

![AccessLint dashboard showing the Open Source plan and access_lint_demo as an active repo][access_lint_dashboard]

### Testing

Let's test it out on a new branch. Run the following in your terminal:

```sh
git checkout -b access-lint-test
```

This should create a new branch in your demo repo. Now, let's scaffold some code:

```sh
bin/rails g scaffold Post title:string content:text
bin/rails db:migrate
```

This will scaffold out some resources for us and add `Post` to our database schema. Most importantly, it will create some new views.

Restart your Rails server and open `localhost:3000/posts` to make sure everything is working correctly

![Scaffolded Rails posts index page with an empty table and a New Post link][posts_index_page]

Let's also make a change to `app/views/posts/_form.html.erb` that will trigger a failing lint. We are going to add an inaccessible image to the Post index page:

Add the following to `app/views/posts/index.html.erb`:

```html
<img
  src="https://images.unsplash.com/photo-1486312338219-ce68d2c6f44d?ixlib=rb-1.2.1&ixid=eyJhcHBfaWQiOjEyMDd9&auto=format&fit=crop&w=1352&q=80"
/>
```

Since this image does not have an `alt` attribute, it should be flagged by AccessLint.

Let's commit this code to see if that is correct:

```sh
git add .
git commit -m "create Post resource"
git push --set-upstream origin access-lint-test
```

Now open the repo on GitHub and open a pull request for these changes:

![GitHub repository page with the “Compare & pull request” button highlighted for the access-lint-test branch][github_new_pr]

AccessLint should run automatically if we have set it up correctly. After it runs, it should flag our missing `alt` attribute:

![AccessLint bot review comment flagging an img tag that is missing an alt attribute][failing_access_lint]

Let's follow the instructions AccessLint has given us to fix the issue and add an `alt` tag to our image:

```html
<img
  alt="person using MacBook Pro"
  src="https://images.unsplash.com/photo-1486312338219-ce68d2c6f44d?ixlib=rb-1.2.1&ixid=eyJhcHBfaWQiOjEyMDd9&auto=format&fit=crop&w=1352&q=80"
/>
```

Let's commit this code to see if that fixes the issue:

```sh
git add .
git commit -m "add alt attribute to image on Post#index"
git push
```

If all is well, the AccessLint check should now pass!

![GitHub pull request showing all checks passed, including the AccessLint review][passing_access_lint]

## Summary

AccessLint is a helpful tool if you want to automated web accessibility testing in your Rails app. Unfortunately, the tool is a bit limited currently.

From the documentation:

> Note that server-side code (e.g. image_tag and label_tag in Rails) is not evaluated. Only fully formed HTML tags will be tested.

Regardless, AccessLint is a nice way to start introducing accessibility testing. Accessibility is very important when developing on the web, and this tool will help make sure your code does not prevent users from interacting with your web app. In future posts, we will continue investigate tools to help us with accessibility in our Rails apps.

As mentioned at the beginning of this post, you cannot fully automate accessibility testing away, and none of these tools are substitutes for actually learning accessibility best practices.

## Resources

- [W3C: Accessibility]
- [The A11Y Project]
- [Accessibility on Rails]

[accesslint]: https://accesslint.com
[here]: https://github.com/andrewmcodes/access_lint_demo
[rails_welcome_page]: <%= imagekit_url 'posts/a11y-in-rails-automated-linting-with-accesslint/rails-welcome-page.jpg', :medium %>
[access_lint_home_page]: <%= imagekit_url 'posts/a11y-in-rails-automated-linting-with-accesslint/access-lint-home-page.jpg', :medium %>
[access_lint_setup]: <%= imagekit_url 'posts/a11y-in-rails-automated-linting-with-accesslint/access-lint-setup.jpg', :medium %>
[github_marketplace]: <%= imagekit_url 'posts/a11y-in-rails-automated-linting-with-accesslint/github-marketplace.jpg' %>
[access_lint_dashboard]: <%= imagekit_url 'posts/a11y-in-rails-automated-linting-with-accesslint/access-lint-dashboard.jpg', :medium %>
[posts_index_page]: <%= imagekit_url 'posts/a11y-in-rails-automated-linting-with-accesslint/posts-index-page.jpg', :medium %>
[github_new_pr]: <%= imagekit_url 'posts/a11y-in-rails-automated-linting-with-accesslint/github-new-pr.jpg', :medium %>
[failing_access_lint]: <%= imagekit_url 'posts/a11y-in-rails-automated-linting-with-accesslint/failing-access-lint.jpg' %>
[passing_access_lint]: <%= imagekit_url 'posts/a11y-in-rails-automated-linting-with-accesslint/passing-access-lint.jpg' %>
[w3c: accessibility]: https://www.w3.org/standards/webdesign/accessibility
[the a11y project]: https://a11yproject.com
[accessibility on rails]: https://reinteractive.com/posts/355-accessibility-on-rails
