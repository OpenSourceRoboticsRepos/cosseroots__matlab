function setup(action)
%% SETUP



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-17
% Changelog:
%   2022-03-17
%       * Initial release



%% Parse arguments

% SETUP()
% SETUP(ACTION)
narginchk(0, 1);

% SETUP()
nargoutchk(0, 0);

% SETUP()
if nargin < 1 || isempty(action)
  action = 'help';
end



%% Algorithm

% Call function
try
  feval(str2func(strtrim(strip(sprintf('setup_%s', action), '_'))));
  
catch me
  help('setup');
  
end



end


function setup_install()
%% SETUP_INSTALL



deps = dependencies();
ndeps = numel(deps);

b = fileparts(mfilename('fullpath'));
vendor = fullfile(b, 'vendor');

try
  for idep = 1:ndeps
    dep = deps(idep);
    dep_dir = fullfile(vendor, dep.name);
    
    fprintf('Cloning %s...%s', dep.repo, newline());
    
    cmds = { ...
        sprintf('git clone --recurse-submodules %s %s', dep.repo, dep_dir) ...
      , sprintf('git -C %s checkout %s', dep_dir, dep.revision) ...
      , sprintf('git -C %s submodule update --init --recursive', dep_dir) ...
    };
    
    status = 0;
    
    while status == 0 && numel(cmds) > 0
      % Get next command
      cmd = cmds{1};
      % Remove command
      cmds(1) = [];
      
      [status, cmdout] = system(cmd);
      
    end
    
    if numel(cmds) > 0
      throw(MException('SETUP:Install:Failure', 'Failure: %s', cmdout));
    end
    
  end
  
catch me
  rmdir(vendor, 's');
  
  throw(me);
  
end


end


function setup_update()
%% SETUP_UPDATE



deps = dependencies();
ndeps = numel(deps);

b = fileparts(mfilename('fullpath'));
vendor = fullfile(b, 'vendor');

try
  for idep = 1:ndeps
    dep = deps(idep);
    dep_dir = fullfile(vendor, dep.name);
    
    fprintf('Updating %s...%s', dep.repo, newline());
    
    cmds = { ...
        sprintf('git -C %s fetch --recurse-submodules --prune --all', dep_dir) ...
      , sprintf('git -C %s checkout %s', dep_dir, dep.revision) ...
      , sprintf('git -C %s submodule update --init --recursive', dep_dir) ...
    };
    
    status = 0;
    
    while status == 0 && numel(cmds) > 0
      % Get next command
      cmd = cmds{1};
      % Remove command
      cmds(1) = [];
      
      [status, cmdout] = system(cmd);
      
    end
    
    if numel(cmds) > 0
      throw(MException('SETUP:Update:Failure', 'Failure: %s', cmdout));
    end
    
  end
  
catch me
  throw(me);
  
end


end


function setup_startup()
%% SETUP_STARTUP



deps = dependencies();
ndeps = numel(deps);

b = fileparts(mfilename('fullpath'));
vendor = fullfile(b, 'vendor');

for idep = 1:ndeps
  dep = deps(idep);
  dep_dir = fullfile(vendor, dep.name);
  
  if 2 == exist(fullfile(dep_dir, 'startup.m'), 'file')
    run(fullfile(dep_dir, 'startup.m'));
  end
  
end


end


function setup_finish()
%% SETUP_FINISH



deps = dependencies();
ndeps = numel(deps);

b = fileparts(mfilename('fullpath'));
vendor = fullfile(b, 'vendor');

for idep = ndeps:-1:1
  dep = deps(idep);
  dep_dir = fullfile(vendor, dep.name);
  
  if 2 == exist(fullfile(dep_dir, 'finish.m'), 'file')
    run(fullfile(dep_dir, 'finish.m'));
  end
  
end


end


function d = dependencies()
%% DEPENDENCIES



p = jsondecode(fileread(fullfile(fileparts(mfilename('fullpath')), 'mlproject.json')));

try
  d = p.dependencies;
  
catch me
  d = [];
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
