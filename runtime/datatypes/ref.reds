Red/System [
	Title:   "Ref! datatype runtime functions"
	Author:  "Vladimir Vasilyev"
	File: 	 %ref.reds
	Tabs:	 4
	Rights:  "Copyright (C) 2020 Red Foundation. All rights reserved."
	License: {
		Distributed under the Boost Software License, Version 1.0.
		See https://github.com/red/red/blob/master/BSL-License.txt
	}
]

ref: context [
	verbose: 0
	
	push: func [
		ref [red-ref!]
	][
		#if debug? = yes [if verbose > 0 [print-line "ref/push"]]
		copy-cell as red-value! ref stack/push*
	]
	
	;-- Codepoints that cannot appear in a bare ref! literal, that is, the ones the
	;-- lexer's S_REF state does not accept as content: NUL, control characters,
	;-- whitespace, and  " # $ ' ( ) , ; < = > @ [ \ ] ^ { }
	;-- Codepoints above 7Fh are always accepted, so only ASCII needs a table.
	;-- Derived from %runtime/lexer.reds lex-classes-buf and the S_REF row of
	;-- %docs/lexer/lexer-FSM.csv; regenerate both together.
	quoting-tbl: protect #{
		0101010101010101010101010101010101010101010101010101010101010101 ;-- 00h-1Fh
		0100010101000001010100000100000000000000000000000000000101010100 ;-- 20h-3Fh
		0100000000000000000000000000000000000000000000000000000101010100 ;-- 40h-5Fh
		0000000000000000000000000000000000000000000000000000000100010000 ;-- 60h-7Fh
	}
	
	#define MAX_REF_CHARS	80h
	
	mold: func [
		ref     [red-ref!]
		buffer  [red-string!]
		only?   [logic!]
		all?    [logic!]
		flat?   [logic!]
		arg     [red-value!]
		part    [integer!]
		indent  [integer!]
		return: [integer!]
		/local
			int	   [red-integer!]
			limit  [integer!]
			s	   [series!]
			unit   [integer!]
			cp	   [integer!]
			idx	   [integer!]
			p	   [byte-ptr!]
			p4	   [int-ptr!]
			head   [byte-ptr!]
			tail   [byte-ptr!]
			esc?   [logic!]
	][
		#if debug? = yes [if verbose > 0 [print-line "ref/mold"]]

		string/append-char GET_BUFFER(buffer) as-integer #"@"

		s: GET_BUFFER(ref)
		unit: GET_UNIT(s)
		NORMALIZE_ANY_STRING_HEAD(ref)
		head: (as byte-ptr! s/offset) + (ref/head << (log-b unit))
		p: head
		tail: as byte-ptr! s/tail
		esc?: no

		while [p < tail][								;-- prescan the whole value for characters needing quotes
			cp: switch unit [
				Latin1 [as-integer p/value]
				UCS-2  [(as-integer p/2) << 8 + p/1]
				UCS-4  [p4: as int-ptr! p p4/value]
			]
			idx: cp + 1
			if all [
				cp < MAX_REF_CHARS
				quoting-tbl/idx <> null-byte
			][
				esc?: yes
				break
			]
			p: p + unit
		]
		unless esc? [return string/form as red-string! ref buffer arg part - 1]

		limit: either OPTION?(arg) [
			int: as red-integer! arg
			int/value
		][0]
		p: head
		tail: either zero? limit [						;@@ rework that part
			as byte-ptr! s/tail
		][
			either negative? part [p][p + (part - 2 << (log-b unit))]
		]
		if tail > as byte-ptr! s/tail [tail: as byte-ptr! s/tail]
		if tail < head [tail: head]

		string/append-char GET_BUFFER(buffer) as-integer #"^""
		while [p < tail][								;-- generate the quoted form
			cp: switch unit [
				Latin1 [as-integer p/value]
				UCS-2  [(as-integer p/2) << 8 + p/1]
				UCS-4  [p4: as int-ptr! p p4/value]
			]
			string/append-escaped-char buffer cp ESC_CHAR all?
			p: p + unit
		]
		string/append-char GET_BUFFER(buffer) as-integer #"^""

		part - ((as-integer tail - head) >> (log-b unit)) - 3	;-- 3: the @ and the two double quotes
	]
	
	init: does [
		datatype/register [
			TYPE_REF
			TYPE_STRING
			"ref!"
			;-- General actions --
			INHERIT_ACTION	;make
			null			;random
			INHERIT_ACTION	;reflect
			INHERIT_ACTION	;to
			INHERIT_ACTION	;form
			:mold
			null			;eval-path
			null			;set-path
			INHERIT_ACTION	;compare
			;-- Scalar actions --
			null			;absolute
			null			;add
			null			;divide
			null			;multiply
			null			;negate
			null			;power
			null			;remainder
			null			;round
			null			;subtract
			null			;even?
			null			;odd?
			;-- Bitwise actions --
			null			;and~
			null			;complement
			null			;or~
			null			;xor~
			;-- Series actions --
			INHERIT_ACTION	;append
			INHERIT_ACTION	;at
			INHERIT_ACTION	;back
			INHERIT_ACTION	;change
			INHERIT_ACTION	;clear
			INHERIT_ACTION	;copy
			INHERIT_ACTION	;find
			INHERIT_ACTION	;head
			INHERIT_ACTION	;head?
			INHERIT_ACTION	;index?
			INHERIT_ACTION	;insert
			INHERIT_ACTION	;length?
			INHERIT_ACTION	;move
			INHERIT_ACTION	;next
			INHERIT_ACTION	;pick
			INHERIT_ACTION	;poke
			null			;put
			INHERIT_ACTION	;remove
			INHERIT_ACTION	;reverse
			INHERIT_ACTION	;select
			null			;sort
			INHERIT_ACTION	;skip
			INHERIT_ACTION	;swap
			INHERIT_ACTION	;tail
			INHERIT_ACTION	;tail?
			INHERIT_ACTION	;take
			null			;trim
			;-- I/O actions --
			null			;create
			null			;close
			null			;delete
			INHERIT_ACTION	;modify
			null			;open
			null			;open?
			null			;query
			null			;read
			null			;rename
			null			;update
			null			;write
		]
	]
]
