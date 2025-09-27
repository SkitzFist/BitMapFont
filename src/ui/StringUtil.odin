package ui

to_cstring :: proc(buf: []u8, str: string) -> cstring {
	n := len(str)
	assert(len(buf) >= n + 1, "buffer to small")

	for i in 0 ..< n {
		buf[i] = str[i]
	}

	buf[n] = 0

	return cstring(raw_data(buf[:n + 1]))
}
