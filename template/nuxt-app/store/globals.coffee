<%_ if (hasLibrary) { _%>
# Passthrough to library
import { state, mutations, actions } from 'library/store/globals'
export { state, mutations, actions }
<%_ } else { _%>
import getGlobals from '~/queries/globals.gql'

# Global data
export state = -> {}

export mutations =

	# Replace the whole state
	set: (state, data) -> Object.assign state, data

export actions =

	# Fetch global data
	fetch: ({ commit }) ->
		commit 'set', await memoizeDuringGenerate =>
			<%_ if (cms == 'craft') { _%>
			@$craft.execute query: getGlobals
			<%_ } else if (cms == 'contentful') { _%>
			@$contentful.getEntry query: getGlobals
			<%_ } _%>

# nuxtServerInit runs for every page rendered during SSG but the globals don't
# change mid-build, so share a single pending request between all pages rather
# than re-querying the CMS for each one.
pendingFetch = null
memoizeDuringGenerate = (fetcher) ->
	return fetcher() unless process.server and process.static
	pendingFetch ?= fetcher()
<%_ } _%>
