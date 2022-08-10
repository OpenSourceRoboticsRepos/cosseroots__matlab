function tspan = parsetspan(tspan, h)
%% PARSETSPAN Parse a time span vector
%
% TSPAN = PARSETSPAN(TSPAN, H)
%
% Inputs:
%
%   TSPAN                   1xN array of timestamps or 1x2 array of [ T0 , TF ]
%                           to parse with step size H.
%
%   H                       Step size used to convert a 1x2 array TSPAN into a
%                           1xN array of timestamps.
%
% Outputs:
% 
%   TSPAN                   1xN array of timestamps where adjacent timestamps
%                           are a time step size of H apart.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-10
% Changelog:
%   2022-08-10
%       * Make publicly accessible function
%   2022-02-24
%       * Initial release



%% Parse arguments

% PARSETSPAN(TSPAN, H)
narginchk(2, 2);

% PARSETSPAN(___)
% TSPAN = PARSETSPAN(___)
nargoutchk(0, 1)



%% Algorithm

if numel(tspan) == 2
  tspan = timespace(tspan(1), tspan(2), h);
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
