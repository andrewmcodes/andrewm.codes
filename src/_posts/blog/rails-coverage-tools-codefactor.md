---
title: "Rails Coverage Tools: CodeFactor"
description: Add CodeFactor to a Ruby on Rails application for automated code review, repository analysis, and README status badges.
urls:
  dev_to: https://dev.to/andrewmcodes/rails-coverage-tools-codefactor-3ee2
tags:
  - rails
  - beginners
  - ruby
date: 2020-03-19 02:20:10.000000000 Z
last_modified_at: 2022-01-29 17:01:41.597000000 Z
categories:
  - tutorials
---

## [CodeFactor](https://codefactor.io)

According to their documentation:

> CodeFactor instantly performs Code Review with every GitHub Commit or PR. Zero setup time. Get actionable feedback within seconds. Customize rules, get refactoring tips and ignore irrelevant issues.

In addition to automated code review, CodeFactor also has auto-fix functionality, which is pretty cool.

For Rails apps specifically, CodeFactor can check:

- Yamllint
- ESLint
- stylelint
- Rubocop

If this sounds interesting, let's look at how to set this up.

## Tutorial

We will be creating a demo app to showcase how to utilize CodeFactor on your projects. The completed code can be found [here](https://github.com/andrewmcodes/codefactor_demo) if you'd like to just look over that.

If you'd like to build it together, let's get started!

### Setup

Let's create a new Rails app and `cd` into it:

```sh
rails new codefactor_demo
cd codefactor_demo
```

### Create Repository

Open GitHub and create a new repository. I named mine `codefactor_demo`.

Open your command line again and let's upstream our code.

```sh
git add .
git commit -m "first commit"
git remote add origin https://github.com/YOUR_USERNAME/codefactor_demo.git
git push -u origin master
```

Your code should now be online in your repo.

### Configuration

Navigate to [codefactor.io](https://codefactor.io) and log in with your preferred method. I chose to use my GitHub account.

![CodeFactor landing page with the GitHub and Bitbucket login buttons highlighted](<%= imagekit_url 'posts/rails-coverage-tools-codefactor/codefactor-landing-page-1.jpg', :medium %>)

Once logged in, you should be taken to your dashboard.

### Add Repository

Let's add a new repository. From your CodeFactor dashboard, click `Add`, next to `Repositories`:

![CodeFactor dashboard with the Add repository button highlighted](<%= imagekit_url 'posts/rails-coverage-tools-codefactor/codefactor-dashboard-2.jpg', :medium %>)

You will be taken to a screen that will let you search and select your desired repo. I am adding our demo project repo:

![CodeFactor Add Repository screen with codefactor_demo selected and the Import button highlighted](<%= imagekit_url 'posts/rails-coverage-tools-codefactor/codefactor-add-repository-3.jpg', :medium %>)

Click the `Import` button to import the repository.

Once your repository has been imported, it will show up on your dashboard:

![CodeFactor dashboard now listing codefactor_demo with an A+ grade](<%= imagekit_url 'posts/rails-coverage-tools-codefactor/codefactor-updated-dashboard-4.jpg', :medium %>)

If we click on our repo, we will be taken to a show page for our repo:

![CodeFactor project page for codefactor_demo showing an A+ code quality grade](<%= imagekit_url 'posts/rails-coverage-tools-codefactor/codefactor-project-page-5.jpg', :medium %>)

From here you can look at information about your repository and configure settings for the tools CodeFactor will use to check your repo.

### README Badge

If we would like to add the CodeFactor README badge to our project, click the badge in the top right corner of the project page:

![CodeFactor project page with the A+ codefactor badge highlighted](<%= imagekit_url 'posts/rails-coverage-tools-codefactor/codefactor-badge-6.jpg', :medium %>)

This will open a modal with a few format options for our badge. I simply copied the markdown code and pasted it on my README.

This badge should update as your code quality changes according to CodeFactor.

## Summary

CodeFactor is a neat tool if you'd like to run some standard linters on your Rails project, like Rubocop and ESLint. The unfortunate part is that it doesn't look like you can add in tools other than the ones provided. The auto-fix functionality is really helpful if you'd not only like to run the linters but add a commit to the branch that fails checks.

Overall, I think this is a tool worth checking out. However, since I don't personally use the available tools for Rails projects, it wasn't as helpful to me personally as I hoped. Hopefully you will find different!

### Helpful links

- [CodeFactor](https://www.codefactor.io)
- [Demo repo](https://github.com/andrewmcodes/codefactor_demo)
- [CodeFactor show page for demo repo](https://www.codefactor.io/repository/github/andrewmcodes/codefactor_demo)
- [CodeFactor Default Configs](https://github.com/codefactor-io/default-configs)

Happy coding!

P.S. If you aren't sure how to set up ESLint, Rubocop, or the other listed linters, leave a comment or message me on [Twitter](https://twitter.com/andrewmcodes) and let me know if you'd like a post about this!
