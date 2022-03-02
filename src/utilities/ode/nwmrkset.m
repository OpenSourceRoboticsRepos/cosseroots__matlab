function options = nwmrkset(varargin)%#codegen
%% NWMRKSET Set Newmark-Beta integrator options
%
% OPTIONS = NWMRKSET() returns the default options for the Newmark-Beta
% integrator scheme.
%
% OPTIONS = NWMRKSET(Name, Value, ...) updates default options with Name/Value
% pair options.
%
% OPTIONS = NWMRKSET(OPTIONS) merges options structure OPTIONS with default
% options.
%
% OPTIONS = NWMRKSET(OLDOPTS, NEWOPTS) updates old options structure OLDOPTS
% with new options structure NEWTOPS.
%
% Inputs:
%
%   OPTIONS                 Structure of options to set.
%
%   OLDOPTS                 Structure of old options to be merged with new
%                           options.
%
%   NEWOPTS                 Structure of new options to be merged into old
%                           options.
%
% Outputs:
%
%   OPTIONS                 Options structure of Newmark-Beta integrator.
%
% See also:
%   NWMRKGET OPTSSET



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-01
% Changelog:
%   2022-03-01
%       * Update H1 documentation
%   2022-02-28
%       * Initial release



%% Parse arguments

% NWMRKSET()
% NWMRKSET(OPTIONS)
% NWMRKSET(OLDOPTS, NEWOPTS)
% NWMRKSET(NAME, VALUE, ...)
narginchk(0, Inf);

% NWMRKSET(___)
% OPTIONS = NWMRKSET(___)
nargoutchk(0, 1);



%% Algorithm

% Merge user-provided options with Newmark-Beta integrator default options
options = optsset(optsset(nwmrkdefaults()), optsset(varargin{:}));



end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
