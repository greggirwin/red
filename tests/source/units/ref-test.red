Red [
	Title:   "Red ref! test script"
	File: 	 %ref-test.red
	Tabs:	 4
	Rights:  "Copyright (C) 2011-2026 Red Foundation. All rights reserved."
	License: "BSD-3 - https://github.com/red/red/blob/origin/BSD-3-License.txt"
]

#include  %../../../quick-test/quick-test.red

~~~start-file~~~ "ref"

;-- Helpers. Test files are concatenated into a single script by the auto-test
;-- generator, so these names are prefixed to avoid clashing with other files.
ref-q: func ["Expected molded form of a ref! whose content needs no escapes"
	s [string!] return: [string!]
][
	rejoin [{@"} s {"}]
]

ref-quoted?: func ["Did MOLD choose the quoted form?"
	r [ref!] return: [logic!]
][
	all [1 < length? mold r  #"^"" = pick mold r 2]
]

===start-group=== "bare ref! literals"

	--test-- "ref-1"  --assert ref? @abc
	--test-- "ref-2"  --assert "@abc" = mold @abc
	--test-- "ref-3"  --assert "abc"  = form @abc
	--test-- "ref-4"  --assert ref? @
	--test-- "ref-5"  --assert ""     = form @
	--test-- "ref-6"  --assert "@"    = mold @
	--test-- "ref-7"  --assert @a-b   = to ref! "a-b"
	--test-- "ref-8"  --assert @a/b   = to ref! "a/b"
	--test-- "ref-9"  --assert @a:b   = to ref! "a:b"
	--test-- "ref-10" --assert @a.b   = to ref! "a.b"
	--test-- "ref-11" --assert 3      = length? @abc

===end-group===

===start-group=== "quoted ref! literals"

	;-- these exercise the toolchain lexer when compiled, and the runtime
	;-- lexer when interpreted
	--test-- "refq-1"  --assert ref? @"a b"
	--test-- "refq-2"  --assert "a b"   = form @"a b"
	--test-- "refq-3"  --assert @"a b"  = to ref! "a b"
	--test-- "refq-4"  --assert @"abc"  = @abc
	--test-- "refq-5"  --assert @""     = @
	--test-- "refq-6"  --assert 3       = length? @"a b"
	--test-- "refq-7"  --assert "a/b c" = form @"a/b c"
	--test-- "refq-8"  --assert "a@b"   = form @"a@b"
	--test-- "refq-9"  --assert "a,b"   = form @"a,b"
	--test-- "refq-10" --assert "a;b"   = form @"a;b"

	;-- caret escapes inside the quoted form
	--test-- "refq-11" --assert {a"b}   = form @"a^"b"
	--test-- "refq-12" --assert "a^/b"  = form @"a^/b"
	--test-- "refq-13" --assert "a^-b"  = form @"a^-b"

	--test-- "refq-14" --assert [@"a b" @plain] = reduce [@"a b" @plain]

===end-group===

===start-group=== "quoted ref! through the runtime lexer"

	--test-- "refl-1"  --assert ref? load {@"a b"}
	--test-- "refl-2"  --assert "a b"  = form load {@"a b"}
	--test-- "refl-3"  --assert "abc"  = form load {@"abc"}
	--test-- "refl-4"  --assert ""     = form load {@""}
	--test-- "refl-5"  --assert {a"b}  = form load {@"a^^"b"}
	--test-- "refl-6"  --assert "a^/b" = form load {@"a^^/b"}
	--test-- "refl-7"  --assert "A B"  = form load {@"A B"}
	--test-- "refl-8"  --assert 2      = length? load/all {@"a b" @c}
	--test-- "refl-9"  --assert all [
		ref? first  load/all {@"a b" @c}
		ref? second load/all {@"a b" @c}
	]
	--test-- "refl-10" --assert (to ref! "a b") == load {@"a b"}

	;-- a ref! literal may not span lines, and there is no {} form
	--test-- "refl-11" --assert error? try [load {@"a}]
	--test-- "refl-12" --assert error? try [load "@^"a^/b^""]
	--test-- "refl-13" --assert error? try [load {@"a^^}]

===end-group===

===start-group=== "ref! mold quotes only when it must"

	;-- characters the lexer accepts as bare content must not be quoted
	--test-- "refm-1"  --assert not ref-quoted? to ref! "plain"
	--test-- "refm-2"  --assert not ref-quoted? to ref! "a%b"
	--test-- "refm-3"  --assert not ref-quoted? to ref! "a+b-c.d/e"
	--test-- "refm-4"  --assert not ref-quoted? to ref! "a:b"
	--test-- "refm-5"  --assert not ref-quoted? to ref! "a!b&c*d?e"
	--test-- "refm-6"  --assert not ref-quoted? to ref! "a_b|c~d"
	--test-- "refm-7"  --assert not ref-quoted? to ref! "0123"
	--test-- "refm-8"  --assert not ref-quoted? to ref! "ünïcodé"
	--test-- "refm-9"  --assert "@plain"     = mold to ref! "plain"
	--test-- "refm-10" --assert "@a%b"       = mold to ref! "a%b"
	--test-- "refm-11" --assert "@a+b-c.d/e" = mold to ref! "a+b-c.d/e"
	--test-- "refm-12" --assert "@ünïcodé"   = mold to ref! "ünïcodé"
	--test-- "refm-13" --assert "@"          = mold to ref! ""

	;-- characters the lexer rejects force the quoted form
	--test-- "refm-14" --assert (ref-q "a b")  = mold to ref! "a b"
	--test-- "refm-15" --assert (ref-q "x,y")  = mold to ref! "x,y"
	--test-- "refm-16" --assert (ref-q "a;b")  = mold to ref! "a;b"
	--test-- "refm-17" --assert (ref-q "[a]")  = mold to ref! "[a]"
	--test-- "refm-18" --assert (ref-q "a(b)") = mold to ref! "a(b)"
	--test-- "refm-19" --assert (ref-q "a{b}") = mold to ref! "a{b}"
	--test-- "refm-20" --assert (ref-q "a<b>") = mold to ref! "a<b>"
	--test-- "refm-21" --assert (ref-q "a=b")  = mold to ref! "a=b"
	--test-- "refm-22" --assert (ref-q "a$b")  = mold to ref! "a$b"
	--test-- "refm-23" --assert (ref-q "a#b")  = mold to ref! "a#b"
	--test-- "refm-24" --assert (ref-q "a'b")  = mold to ref! "a'b"
	--test-- "refm-25" --assert (ref-q "a\b")  = mold to ref! "a\b"
	--test-- "refm-26" --assert (ref-q "a@b")  = mold to ref! "a@b"
	--test-- "refm-27" --assert (ref-q "a ü")  = mold to ref! "a ü"
	--test-- "refm-28" --assert (ref-q "  ")   = mold to ref! "  "

	--test-- "refm-29" --assert (ref-q "a b")  = mold/all to ref! "a b"
	--test-- "refm-30" --assert "a b"          = form to ref! "a b"

	;-- MOLD/PART truncates a ref! exactly as it truncates the same file!
	--test-- "refm-36" --assert "@ab"    = mold/part @abc 3
	--test-- "refm-37" --assert "@abc"   = mold/part @abc 4
	--test-- "refm-38" --assert "@abc"   = mold/part @abc 9
	--test-- "refm-39" --assert {@"}     = mold/part to ref! "a b" 2
	--test-- "refm-40" --assert {@"a }   = mold/part to ref! "a b" 4
	--test-- "refm-41" --assert {@"a b}  = mold/part to ref! "a b" 5
	--test-- "refm-42" --assert {@"a b"} = mold/part to ref! "a b" 6
	--test-- "refm-43" --assert {@"a b"} = mold/part to ref! "a b" 99

	;-- characters needing a caret escape inside the quoted form
	--test-- "refm-31"
		ref-r: to ref! {a"b}
	--assert all [ref-quoted? ref-r  ref-r == load mold ref-r  {a"b} = form ref-r]
	--test-- "refm-32"
		ref-r: to ref! "a^/b"
	--assert all [ref-quoted? ref-r  ref-r == load mold ref-r  "a^/b" = form ref-r]
	--test-- "refm-33"
		ref-r: to ref! "a^-b"
	--assert all [ref-quoted? ref-r  ref-r == load mold ref-r  "a^-b" = form ref-r]
	--test-- "refm-34"
		ref-r: to ref! "a^^b"
	--assert all [ref-quoted? ref-r  ref-r == load mold ref-r  "a^^b" = form ref-r]
	--test-- "refm-35"
		ref-r: to ref! {"}
	--assert all [ref-quoted? ref-r  ref-r == load mold ref-r  {"} = form ref-r]

===end-group===

===start-group=== "ref! mold round-trips"

	--test-- "refr-1"
		ref-ok?: yes
		foreach ref-s [
			"plain" "" "a b" {a"b} "a^/b" "a^-b" "a^^b" "x,y" "a@b" "a;b"
			"[a]" "a(b)" "a{b}" "a<b>" "a=b" "a$b" "a#b" "a'b" "a\b" "a%b"
			"a:b" "a/b" "ünïcodé" "a ü" "  " {"} "0123" "a!b&c*d?e"
		][
			ref-r: to ref! ref-s
			ref-back: try [load mold ref-r]
			unless all [
				not error? :ref-back
				ref? :ref-back
				ref-back == ref-r
			][
				ref-ok?: no
				print ["ref round-trip failed for" mold ref-s "molded as" mold ref-r]
			]
		]
	--assert ref-ok?

===end-group===

===start-group=== "ref! is otherwise unchanged"

	--test-- "refx-1"  --assert find any-string! ref!
	--test-- "refx-2"  --assert not find any-string! integer!
	--test-- "refx-3"  --assert ref! <> file!
	--test-- "refx-4"  --assert @a   = copy/part @ab 1
	--test-- "refx-5"  --assert "@b" = mold next @ab
	--test-- "refx-6"  --assert "ab" = form @ab
	--test-- "refx-7"  --assert @ba  = reverse copy @ab
	--test-- "refx-8"  --assert 2    = length? @ab

	;-- ref! is a series and supports APPEND, like file! and url!
	--test-- "refa-1"  --assert @ab   = append copy @a "b"
	--test-- "refa-2"  --assert "@ab" = mold append copy @a "b"
	--test-- "refa-3"  --assert @abc  = append copy @a @bc
	--test-- "refa-4"  --assert ref?  append copy @a "b"
	--test-- "refa-5"  --assert @ab   = head insert copy @b "a"
	--test-- "refa-6"  --assert 3     = length? append copy @a "bc"

	;-- appending a character the lexer rejects makes MOLD switch to the quoted form
	--test-- "refa-7"  --assert (ref-q "a b") = mold append copy @a " b"
	--test-- "refa-8"  --assert "@ab"         = mold append copy @"a" "b"

	;-- a quoted ref! stays quoted through COPY, and its parts mold on their own terms
	--test-- "refx-9"  --assert (ref-q "a b") = mold copy @"a b"
	--test-- "refx-10" --assert "@b"          = mold skip @"a b" 2

	;-- a double quote after the first character still ends the ref
	--test-- "refx-11" --assert 2 = length? load/all {@a"b"}
	--test-- "refx-12" --assert all [
		ref?    first  load/all {@a"b"}
		string? second load/all {@a"b"}
	]

	;-- neighbouring types are untouched
	--test-- "refx-13" --assert file?   load {%"a b"}
	--test-- "refx-14" --assert file?   load {%abc}
	--test-- "refx-15" --assert email?  load {a@b.c}
	--test-- "refx-16" --assert issue?  load {#issue}
	--test-- "refx-17" --assert url?    load {http://a.b}
	--test-- "refx-18" --assert string? load {"a b"}

===end-group===

~~~end-file~~~
