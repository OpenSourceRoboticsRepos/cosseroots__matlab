classdef DiscreteForce < robotics.force.Force
  %% DISCRETEFORCE
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = DiscreteForce(varargin)
      %% DISCRETEFORCE
      
      
      
      % Construct object
      obj@robotics.force.Force();
      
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
  methods ( Sealed )
    
    function F = value(obj, t, k)
      %% VALUE
      %
      % F = VALUE(OBJ, T, K)
      %
      % Inputs:
      %
      %   T                 1xT array
      %
      %   K                 7xT array
      %
      % Outputs:
      %
      %   F                 6xT array
      
      
      
      F = valueImpl(obj, t, k);
      
    end
    
    
    function vF = variation(obj, t, k, vk)
      %% VARIATION
      %
      % VF = VARIATION(OBJ, T, K, VK)
      %
      % Inputs:
      %
      %   T                 1xT array
      %
      %   K                 7xT array
      %
      %   VK                6xVxT array
      %
      % Outputs:
      %
      %   VF                6xVxT array
      
      
      
      vF = variationImpl(obj, t, k, vk);
      
    end
    
  end
  
  
  
  %% MIXIN METHODS
  methods ( Access = protected )
    
    function f = valueImpl(obj, t, k)
      %% VALUEIMPL
      
      
      
      f = zeros(6, numel(t));
      
    end
    
    
    function vf = variationImpl(obj, t, k, vk);
      %% VARIATIONIMPL
      
      
      
      vf = zeros(6, size(vk, 2), numel(t));
      
    end
    
  end
  
end
