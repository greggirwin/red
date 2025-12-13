Red [
	Title:   "GIF codec"
	Author:  "Qingtian Xie"
	File:	 %GIF.red
	Tabs:	 4
	Rights:  "Copyright (C) 2015-2018 Red Foundation. All rights reserved."
	License: {
		Distributed under the Boost Software License, Version 1.0.
		See https://github.com/red/red/blob/master/BSL-License.txt
	}
]

register-codec context [
	title: "GIF format image codec"
	name: 'GIF
	mime-type: [image/gif]
	suffixes: [%.gif]
	
	;encode: routine [img [image!] where [any-type!]][
	encode: routine [img [image!] /local where [red-value!]][
		where: none-value
		#if not find [Android Linux FreeBSD NetBSD Syllabe] OS [
			stack/set-last as cell! image/encode img where IMAGE_GIF
		]
	]

	decode: routine [data [any-type!]][
		#if not find [Android FreeBSD NetBSD Syllabe] OS [
			stack/set-last as cell! image/decode data
		]
	]
]