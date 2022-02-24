function dflts = nwmrkdefaults()
%% NWMRKDEFAULTS Newmark-Beta integrator default options
%
% Outputs:
%
%   DEFAULTS                Structure



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-02-20
% Changelog:
%   2022-02-20
%       * Initial release



%% Parse arguments

% NWMRKDEFAULTS()
narginchk(0, 0);

% DEFAULTS = NWMRKDEFAULTS()
nargoutchk(0, 1);



%% Algorithm

% Make options persistent
persistent options

% Initialize persistent variable
if isempty(options)
  % Structure of default Newmark options
  options = struct( ...
      'StepSize', 1e-3 ...
    , 'Beta', 1 / 6 ...
    , 'Gamma', 1 / 2 ...
  );

end

% Assign outputs
dflts = options;



end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
