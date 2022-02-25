function options = nwmrkset(varargin)
%% NWMRKSET Newmark-Beta integrator options setter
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

% NWMRKSET()
narginchk(0, Inf);

% DEFAULTS = NWMRKSET()
nargoutchk(0, 1);

% NWMRKSET()
if nargin == 0 && nargout == 0
  fprintf('             Beta: [ positive scalar {1 / 6} ]%s', newline());
  fprintf('            Gamma: [ positive scalar {1 / 2} ]%s', newline());
  fprintf('         StepSize: [ positive scalar {5 * 1e-3} ]%s', newline());
  fprintf('FunctionTolerance: [ positive scalar {5 * 1e-9} ]%s', newline());
  fprintf('    StepTolerance: [ positive scalar {1e-6} ]%s', newline());
  fprintf(newline());
  return;
end

% NWMRKSET(OPTIONS)
if nargin == 1 && isstruct(varargin{1})
  options = varargin{1};
elseif nargin == 2 && isstruct(varargin{1}) && isstruct(varargin{2})
  options = mergestructs(varargin{1}, varargin{2});
else
  options = cell2struct(varargin(2:2:end), varargin(1:2:end), 2);
end



%% Algorithm

% Make options persistent
persistent defaults

% Initialize persistent variable
if isempty(defaults)
  % Structure of default Newmark options
  defaults = struct( ...
      'Beta', 1 / 6 ...
    , 'Gamma', 1 / 2 ...
    , 'StepSize', 5 * 1e-3 ...
    , 'FunctionTolerance', 5 * 1e-9 ...
    , 'StepTolerance', 1e-6 ...
  );

end

% Merge defaults with given options
options = mergestructs(defaults, options);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
