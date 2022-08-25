classdef BodyController < robotics.controller.Controller
  %% BODYCONTROLLER Control any property of a body
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    % Set point of controller
    SetPoint (:, 1) double = []
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = BodyController(varargin)
      %% BODYCONTROLLER
      
      
      
      obj@robotics.controller.Controller();
      
      % Set defaults
      set( ...
          obj ...
        , 'SetPoint', zeros(0, 1) ...
      );
      
      % Set user-defined properties
      if nargin > 0
        set(obj, varargin{:});
      end
      
    end
    
  end
  
end
