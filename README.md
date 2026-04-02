# sustainers

A Haskell package providing a library and executable to identify all of the
maintainers recorded on Hackage for a given set of Haskell packages on
Hackage.

The set of Haskell packages can be specified on the command line or, in the
alternative, piped from the output of the `stack ls dependencies` command.

For example, command:

~~~text
get-maintainers base stack
~~~

or

~~~text
stack ls dependencies | get-maintainers
~~~
