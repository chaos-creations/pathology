/// Clients connected from the server's own machine get no lobby music.
/client/playtitlemusic(vol = 85)
	var/static/list/local_addresses = list("127.0.0.1", "::1")
	// The address is null for the client hosting the world in Dream Seeker.
	if(isnull(address) || (address in local_addresses))
		return
	return ..()
