function test_nwmrkint()
%% TEST_NWMRKINT



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-02-28
% Changelog:
%   2022-02-28
%       * Initial release



%% Parse arguments

% TEST_NWMRKINT()
narginchk(0, 0);

% TEST_NWMRKINT(___)
nargoutchk(0, 0);



%% Algorithm

% Time vector
t0 = 0;
tf = 10;
tspan = [ t0 , tf ];
h = 5 * 1e-3;

options = nwmrkset('StepSize', h);

% Inital values
u0 = [ ...
  0.0 ; ...
  0.0 ; ...
];
udot0 = [ ...
  0.5 ; ...
  0.0 ; ...
];
uddot0 = [ ...
  0.0 ; ...
  0.0 ; ...
];

% Integrate with Newmark-Beta scheme
[t, u, udot, uddot, output] = nwmrkint( ...
    @(t, u, udot, uddot, up, udotp, uddotp, options) dynamics_equilibrium(t, u, udot, uddot, options) ...
  , tspan ...
  , u0, udot0, uddot0 ...
  , options ...
);

plot_solutions(t, u, udot, uddot, options);


end



function [res, jac] = dynamics_equilibrium(t, u, udot, uddot, options)
%% DYNAMICS_EQUILIBRIUM



h = nwmrkget(options, 'StepSize', 1e-3, 'fast');
b = nwmrkget(options, 'Beta', 1 / 4, 'fast');
g = nwmrkget(options, 'Gamma', 1 / 2, 'fast');

% Mass matrix
M = diag([2, 1]);
% Damping matrix
C = zeros(2, 2);
% Stiffness matrix
K = [ ...
  +6 , -2 ; ...
  -2 , +4 ; ...
];

% Dynamcis residual
res = M * uddot + C * udot + K * u - excitation(t, u, udot);

jac = M + g * h * C + b * h * h * K;

end



function f = excitation(~, ~, ~)
%% EXCITATION



f = [ ...
   0.0 ; ...
  12.0 ; ...
];


end



function plot_solutions(t, u, udot, uddot, options)
%% PLOT_SOLUTIONS



u     = transpose(u);
udot  = transpose(udot);
uddot = transpose(uddot);

n = size(u, 1);

h = nwmrkget(options, 'StepSize', 1e-3, 'fast');
b = nwmrkget(options, 'Beta', 1 / 4, 'fast');
g = nwmrkget(options, 'Gamma', 1 / 2, 'fast');

hf = figure();
hax = axes('Parent', hf);
hax.NextPlot = 'add';
hp = gobjects(1, n);
for in = 1:n
  hp(in) = plot(hax, t, u(in,:), 'DisplayName', sprintf('$u_{%d}$', in));
end
hax.NextPlot = 'replace';
hax.Title.Interpreter = 'latex';
hax.Title.String = 'Newmark Integration';
hax.Title.FontSize = 16;
hax.Subtitle.Interpreter = 'latex';
hax.Subtitle.String = sprintf('Time step: $%.3f\\mathrm{s}$', h);
hax.Subtitle.FontSize = 12;
hax.XAxis.Label.Interpreter = 'latex';
hax.XAxis.Label.String = 'Time $t / \mathrm{s}$';
hax.YAxis.Label.Interpreter = 'latex';
hax.YAxis.Label.String = 'Displacement $u_{i} / \mathrm{m}$';

hl = legend(hax, hp);
hl.Interpreter = 'latex';
hl.Location = 'best';


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
