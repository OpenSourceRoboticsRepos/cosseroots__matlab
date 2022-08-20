function inck = nwmrkincscale(inck, options)
%% NWMRKINCSCALE Scale Newmark-Beta increment if solver operates in Position mode
%
% INCK = NWMRKINCSCALE(INCK, OPTIONS) scales current increment INCK by 1 / (
% BETA * H * H ) if the Newmark-Beta integrator is set to operate in position
% mode.
%
% Inputs:
%
%   INCK                    Description of argument INCK
% 
%   OPTIONS                 Description of argument OPTIONS
%
% Outputs:
%
%   INCK                    Description of argument INCK



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-20
% Changelog:
%   2022-08-20
%     * Replace `NWMRKGET` and `ODEGET` by `OPTSGET`
%   2022-04-07
%     * Initial release



%% Parse arguments

% NWMRKINCSCALE(INCK, OPTIONS)
narginchk(2, 2);

% NWMRKINCSCALE(___)
% INCK = NWMRKINCSCALE(___)
nargoutchk(0, 1);



%% Algorithm

% Get integrator mode
slvrmd = lower(optsget(options, 'Mode', 'acceleration', 'fast'));

% In "position" update mode, we need to change the step size which is usually
% on an acceleration level to a position level
if isequal(char(slvrmd), 'position')
  % Extract parametrization of Newmark-Beta scheme from options structure
  b = optsget(options, 'Beta',     1 / 6,    'fast');
  % g = optsget(options, 'Gamma',    1 / 2,    'fast');
  h = optsget(options, 'StepSize', 5 * 1e-3, 'fast');
  
  % Scale INCK assuming it to be an acceleration increment to it being a
  % position increment
  inck = inck / ( b * h * h );
  
end



end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
