Red [
	Title:   "Red codec-related utility functions"
	Author:  "Gregg Irwin"
	File: 	 %codecs.red
	Tabs:	 4
	Rights:  "Copyright (C) 2025 Red Foundation. All rights reserved."
	License: {
		Distributed under the Boost Software License, Version 1.0.
		See https://github.com/red/red/blob/master/BSL-License.txt
	}
]

{
	; Load and Save don't support codec options, only defaults
	load data
	save where data
	load/as data type
	save/as data type

	; Encode/Decode support options, but not direct I/O
	encode data type
	decode data type
	encode/options data type opts
	decode/options data type opts
	
	To support codec options from loads/save, we could make the arg a block,
	where the first value is the type, and the second arg is the options.

	; With encode/decode+opts, these really don't offer value (but are shorter)
	to-*		; to-csv data = encode data 'csv
	load-*

	load CSV	
		"Converts CSV text to a block of rows, where each row is a block of fields."
		/with	; delim
			delimiter [char! string!] "Delimiter to use (default is comma)"
		/header		"Treat first line as header; implies /as-columns if /as-records is not used"
		/as-columns	"Returns named columns; default names if /header is not used"
		/as-records	"Returns records instead of rows; default names if /header is not used"
		/flat		"Returns a flat block; you need to know the number of fields"
		/trim		"Ignore spaces between quotes and delimiter"
		/quote
			qt-char [char!] "Use different character for quotes than double quote (^")"
		; suggest	
		/as format [block flat-block columns records]
	to-CSV
		/with "Delimiter to use (default is comma)"
			delimiter [char! string!]
		/skip	"Treat block as table of records with fixed length"
			size [integer!]
		/quote
			qt-char [char!] "Use different character for quotes than double quote (^")"
	to-JSON
		/pretty indent [string!] "Pretty format the output, using given indentation"
		/ascii "Force ASCII output (instead of UTF-8)"
	to-XML
		/as "Format of the source data [triples compact key-val]"
			fmt [word!]
		/pretty "Pretty format the output, using given indentation."
			indent [string!]
	load-XML
		/as "Select output format [triples compact key-val]"
			fmt [word!]
		/meta "Preserve meta data"
		/str-keys "Leave keys as strings"

		default-opts: #[
			include-meta?: #(false)	; export metada also
			str-keys?: #(false)		; leave keys as strings
			text-mark: text!		; text sigil for the COMPACT format
			trace?: #(false)		; use PARSE-TRACE instead of PARSE (debug)
			format: triples			; format to use
			indentation: "    "		; indentation spet to use
			pretty?: #(false)		; multiline output
		]
		; session
		current-indentation: ""

	
	Can you get a codec and work against that, or do you only ever work
	through APIs it provides, and all internals are hidden?
	
	You can always get them via, e.g., `system/codecs '<type>`, but then
	what do you do? That tells you nothing of instances of that codec
	which might be running, but you could make new instances from that,
	which may be best done via helpers. And how do you track them?
	
	For authors, how do you know, mark, and separate code and data that
	need to be instanced, and will doing that manually just lead to more
	errors, even if there are not many codecs, and they are heavily tested.
	
	https://pkg.go.dev/context
	cancel-token
	deadline [date! time! function!] ; date=absolute timeout, time=relative to now timeout, func=callback
	
	Could we support a URL scheme that dispatches to codecs, like file URIs?
	https://en.wikipedia.org/wiki/File_URI_scheme
	e.g. JSON://
	Then options could be done like key-val query params.
	
}

; Following how GPIO scheme does it...
;register-codec make system/standard/codec []

check-codec-name: function [
    codec [word! object!] "Codec name, or codec made from system/standard/codec"
][
	name: either object? codec [codec/name][codec]
	if not word? name [
		cause-error 'script 'expect-type ['codec 'name word!]
	]
	either system/codecs/:name ['in-use]['available]
]

register-codec: function [
    "Registers a new codec for automatic dispatch from load/save and encode/decode"
    codec [object!] "Made from system/standard/codec"
][
	name: codec/name
;	if not word? name [
;		cause-error 'script 'expect-type ['codec 'name word!]
;	]
	check-codec-name name
    either system/codecs/:name [
    	cause-error 'access 'dup-codec [name]
    ][
        system/codecs/:name: codec
    ]
]

; The reason to have this is that you can't register a new codec over an
; existing one. You first have to remove the original. This is still not
; secure, unless we have a protect option for codecs. e.g. a user could
; protect codecs they don't want changed, so they can't be replaced. You
; still have to protect the code of course. To unprotect something, we
; need a system where a key is used in original source to protect a value,
; when then also has to be applied to unprotect it. Then, crucially, make
; sure that those calls can't sniff the key for others to use.
unregister-codec: function [
    "Unegisters a codec; returns true if it existed, false otherwise"
    codec [word! object!] "Codec name, or codec made from system/standard/codec"
][
	name: either object? codec [codec/name][codec]
	check-codec-name name
;	if not word? name [
;		cause-error 'script 'expect-type ['codec 'name word!]
;	]
	either none? system/codecs/:name [false][
		remove/key system/codecs name
		true
	]
]

codec-help: function [
    "Show help for a given codec"
    codec [word! object!] "Codec name, or codec made from system/standard/codec"
][
	name: either object? codec [codec/name][codec]
	check-codec-name name
;	if not word? name [
;		cause-error 'script 'expect-type ['codec 'name word!]
;	]
	;if word? codec [codec: system/codecs/:codec]
	; codec will now be either an object or none
	; TBD: look for a cleaner way to vet name and avoid reassigning object args
	if codec: system/codecs/:name [
		
	]
]
