classdef Controller < robotics.System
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
  
  
  
  %% ABSTRACT METHODS
  methods ( Access = protected )
    
    function setupImpl(obj)
      %% Set-up the controller
    end
    
    function resetImpl(obj)
      %% RESET Reset the controller
    end
    
    function varargout = stepImpl(obj, varargin)
      %% STEP Time step the controller
    end
    
  end
  
end
