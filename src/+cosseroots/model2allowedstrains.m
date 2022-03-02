function xia = model2allowedstrains(varargin)%#codegen
%% MODEL2ALLOWEDSTRAINS Turns a rod model into set of allowed strains
%
% XIA = MODEL2ALLOWEDSTRAINS(MODEL) creates the set of allowed strains for the
% given model name.
%
% XIA = MODEL2ALLOWEDSTRAINS(MODEL1, MODEL2, ..., MODELN) combines the different
% model names and returns the set of allowed strains. Later model identifiers
% overwrite previous ones i.e., {'extensible', 'inextensible'} would provide an
% inextensible rod.
%
% Inputs:
%
%   MODELX                  A descriptive, case-insensitive model identifier .
%                           Supported identifiers are:
%                           * inextensible
%                           * extensible
%                           * reissner
%                           * cosserat
%                           * kirchhoff
%                           * shearfree
%
% Outputs:
%
%   XIA                     6x1 logical vector which strains are allowed sorted
%                           as XIA = [ K1 , K2 , K3 , G1 , G2 , G3 ]



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-01
% Changelog:
%   2022-03-01
%       * Update H1 documentation
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%   2021-11-05
%       * Initial release



%% Parse arguments

% MODEL2ALLOWEDSTRAINS(MODEL)
narginchk(1, Inf);
% MODEL2ALLOWEDSTRAINS(___)
% XIA = MODEL2ALLOWEDSTRAINS(___)
nargoutchk(0, 1);



%% Parse nmodel parts and finish

% Default model is a Reissner/Cosserat beam
xia = [ 1 , 1 , 1 , 1 , 1 , 1 ];

% Loop over each part
for ipart = 1:nargin
  switch lower(varargin{ipart})
    case 'inextensible'
      xia(4) = 0;

    case 'extensible'
      xia(4) = 1;

    case 'kirchhoff'
      xia(1) = 1;
      xia(2) = 1;
      xia(3) = 1;
      xia(5) = 0;
      xia(6) = 0;

    case {'cosserat', 'reissner'}
      xia(1) = 1;
      xia(2) = 1;
      xia(3) = 1;
      xia(4) = 1;
      xia(5) = 1;
      xia(6) = 1;

    case {'shearfree'}
      xia(5) = 0;
      xia(6) = 0;

  end

end

% Turn into a logical array
xia = xia > 0;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
