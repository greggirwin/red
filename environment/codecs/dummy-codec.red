Red [
	Title:   "Dummy codec"
	Author:  "Gregg Irwin"
	File:    %dummy-codec.red
	Purpose: "Test codec interfaces"
	Rights:  "Copyright (C) 2025 Red Foundation. All rights reserved."
	License: {
		Distributed under the Boost Software License, Version 1.0.
		See https://github.com/red/red/blob/master/BSL-License.txt
	}
]

register-codec context [
	;-- Standard Codec Spec
	title:     "Dummy codec"
	name:      'dummy
	mime-type: [application/dummy]
	suffixes:  [%.dummy]
	decode-options:   #[
		decode-opt-1: 1
		decode-opt-2: "decode default"
	]
	encode-options:   #[
		encode-opt-1: 11
		encode-opt-2: "encode default"
	]
	session:   none
	help:      none		; update HELP to look for HELP in objects, and dispatch to that.
	;-- Public Methods
	;encode: func [data [any-type!] where [file! url! none!]] [
	encode: func [
		data [any-type!] "The data to encode."
		/options opts [map!] "Encoding options."
	][
		to-dummy/:options data opts
	]
	decode: func [
		text [string! binary! file!] "The data to decode."
		/options opts [block! map!] "Decoding options."
	][
		if file?   text [text: read text]
		if binary? text [text: to string! text]
		load-dummy/:options text opts
	]

; How do we determine what needs to be copied for safe streaming or re-entrant
; calls? Only the author of the codec *may* know that, and they may also be
; wrong. Since it may be making parse rules dynamically from options, code itself
; is also changing. So the only truly safe thing to do may be to deep clone the
; codec, which means making sure we have all the bits in place to do that for
; maps and objects cleanly (which it currently isn't).
; A thought on reentrancy is a JSON file that needs to use a different subset or
; rules for a sub-object. I think that's a user problem and special case, which
; Red doesn't need to handle. If we have some kind of callback, e.g. where a
; caller can set a flag to stop and return, anything can happen. If they make a
; reentrant call, that's on them, and it isn't guaranteed to work, as there is
; only one input stream to be parsed, unless we deep clone and instantiate.
;
; How does this also apply to AWK/GREP?
;

	;---------------------------------------------------------------------------
	;-- Implementation
	;---------------------------------------------------------------------------
	;-- Decoder
	;---------------------------------------------------------------------------
	
	decode-ctx: context [

		;-----------------------------------------------------------
		;-- Main decoder func

		set 'load-dummy func [
			"Convert a DUMMY string to Red data"
			input [string!] "The DUMMY string"
			/options opts [block! map!] "Optional features in [name: value] format."
		][
			_out: _res: copy []		; These point to the same position to start with
			mark: last-lf: input
			line-ct: 1
			either parse/case input json-value [pick _out 1] [
				make error! form reduce [
					"Invalid DUMMY string."
					"Line:"   line-ct
					"Index:"  index? mark
					"Column:" offset? last-lf mark
					"Near:"   either tail? mark ["<end of input>"] [mold copy/part mark 40]
				]
			]
		]
	]

	;---------------------------------------------------------------------------
	;-- Encoder
	;---------------------------------------------------------------------------
	encode-ctx: context [

		set 'to-dummy function [
			"Convert Red data to a DUMMY string"
			data
			/options opts [block! map!] "Optional features in [name: value] format."
			;/pretty indent [string!] "Pretty format the output, using given indentation"
			;/ascii "Force ASCII output (instead of UTF-8)"
		][
		    ;if options [set/any spec make object! opts]
			reset-default-opts
			if opts [
				vet-options opts ; causes error if invalid
				init-state opts/indent-size opts/ascii-only? ;indent ascii
			]
			result: make string! 4000
			red-to-json-value result data
		]
		
		reset-default-opts: does [
			
		]
		
		vet-options: func [opts [map!]][
			if not all [
				any [none? opts/indent-size integer? opts/indent-size]
				any [none? opts/ascii-only? logic? opts/ascii-only?]
			][
				cause-error 'access 'invalid-spec opts
			]
		]
		
	]

	
]
