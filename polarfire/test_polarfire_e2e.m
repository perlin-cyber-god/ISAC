function test_polarfire_e2e()
% Root-level smoke-test launcher. Works from the PolarFire project root.
root = fileparts(mfilename('fullpath'));
addpath(genpath(root));
% The implementation is maintained in integration/test_polarfire_e2e.m.
% Avoid name shadowing by invoking the test body via a distinct internal name.
pf_e2e_smoke_test_impl();
end
