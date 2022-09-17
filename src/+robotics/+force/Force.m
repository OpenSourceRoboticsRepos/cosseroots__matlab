classdef ( Abstract ) Force < handle ...
    & matlab.mixin.SetGet
  %% FORCE
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    % Parent body of this force, either a body or a joint
    Parent (1, :)
    
  end
  
  
  
  %% READ-ONLY PROPERTIES
  properties ( SetAccess = protected )
    
    IsGlobal (1, 1) logical
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Force(varargin)
      %% FORCE
      
      
      
      % Construct object
      obj@handle();
      obj@matlab.mixin.SetGet();
      
      % Set defaults
      set( ...
          obj ...
        , 'Parent'    , [] ...
        , 'IsGlobal'  , true ...
      );
      
      % Set user-defined properties
      if nargin > 0
        set( ...
            obj ...
          , varargin{:} ...
        );
      end
      
    end
    
  end
  
  
  
  %% EVALUATION METHODS
  methods ( Abstract )
    
    f = value(obj, varargin)
      %% VALUE
    
    
    vf = variation(obj, varargin)
      %% VARIATION
      
  end
  
end
