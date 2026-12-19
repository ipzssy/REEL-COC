local process = require("@lune/process")
local T = require("./harness")
for _, nom in process.args do
	T.suite(nom, require(`./{nom}.spec`))
end
T.finish()
