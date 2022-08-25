classdef SystemController < robotics.controller.Controller
  %% SYSTEMCONTROLLER
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = SystemController(varargin)
      %% SYSTEMCONTROLLER
      
      
      
      obj@robotics.controller.Controller();
      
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
