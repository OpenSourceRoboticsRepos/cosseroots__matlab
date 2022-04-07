function options = nwmrkdefaults()
%% NWMRKDEFAULTS Structure of Newmark-Beta integrator default options
%
% OPTIONS = NWMRKDEFAULTS() returns the default options for Newmark-Beta time
% integrator.
%
% Outputs:
%
%   OPTIONS                 Structure with options for Newmark-Beta integrator.
%
% See also:
%   NWMRKSET NWMRKGET



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-02-28
% Changelog:
%   2022-02-28
%       * Initial release



%% Parse arguments

% NWMRKDEFAULTS()
narginchk(0, 0);

% OPTIONS = NWMRKDEFAULTS()
nargoutchk(0, 1);



%% Algorithm

% Persistent options storage
persistent defaults

% Populate default options
if isempty(defaults)
  defaults = struct( ...
      'Beta', 1 / 6 ...
    , 'CorrectFcn', @nwmrkcorrect ...
    , 'FunctionTolerance', 1e-6 ...
    , 'Gamma', 1 / 2 ...
    , 'MaxIterations', 50 ...
    , 'Method', 'NewtonRapshon' ...
    , 'Mode', 'acceleration' ...
    , 'PredictFcn', @nwmrkpredict ...
    , 'StepSize', 5 * 1e-3 ...
    , 'StepTolerance', 1e-6 ...
  );

end

% Assign output
options = defaults;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
