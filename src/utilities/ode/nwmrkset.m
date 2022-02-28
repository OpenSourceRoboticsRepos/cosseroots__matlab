function options = nwmrkset(varargin)%#codegen
%% NWMRKSET
%
% Inputs:
%
%   VARARGIN                Description of argument VARARGIN
%
% Outputs:
%
%   OPTIONS                 Description of argument OPTIONS



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-02-28
% Changelog:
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
