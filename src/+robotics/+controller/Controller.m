classdef ( Hidden ) Controller < robotics.System
  %% CONTROLLER
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Controller(varargin)
      %% CONTROLLER
      
      
      
      obj@robotics.System();
      
%       % Set defaults
%       set( ...
%           obj ...
%       );
      
      % Set user-defined properties
      if nargin > 0
        set(obj, varargin{:});
      end
      
    end
    
  end
  
end
