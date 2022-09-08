classdef Force < handle ...
    & matlab.mixin.SetGet
  %% FORCE
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    Parent (1, :)
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Force()
      %% FORCE
      
      
      
      % Construct object
      obj@handle();
      obj@matlab.mixin.SetGet();
      
      % Set defaults
      set( ...
          obj ...
        , 'Parent', [] ...
      );
      
    end
    
  end
  
  
  
  %% GENERAL METHODS
  methods ( Sealed )
    
    function F = value(obj, varargin)
      %% VALUE
      %
      % F = VALUE(OBJ, BODY, T, K)
      %
      % Inputs:
      %
      %   OBJ               Force object.
      %
      %   BODY              Body object.
      % 
      %   T                 Scalar time.
      %
      %   K                 Kinematic state with fields
      %                       g       7x1
      %                       eta     6x1
      %                       etadot  6x1
      %
      % Outputs:
      %
      %   F                 6x1 array of forces on body.
      
      
      
      F = valueImpl(obj, varargin{:});
      
    end
    
    
    function vF = variation(obj, varargin)
      %% VARIATION
      %
      % VF = VARIATION(OBJ, BODY, T, K, VK)
      %
      % Inputs:
      %
      %   OBJ               Force object.
      %
      %   BODY              Body object.
      %
      %   T                 Scalar time.
      %
      %   K                 Kinematic state with fields
      %                       g       7x1
      %                       eta     6x1
      %                       etadot  6x1
      %
      %   VK                State of kinematic variation with fields
      %                       zeta    6xV
      %                       eta     6xV
      %                       etadot  6xV
      %
      % Outputs:
      %
      %   VF                6xV variation of force for V variations.
      
      
      
      vF = variationImpl(obj, varargin{:});
      
    end
    
  end
  
  
  
  %% INTERNAL IMPLEMENTATION METHODS
  methods ( Access = protected )
    
    function F = valueImpl(obj, bdy, t, k)
      %% VALUEIMPL
      
      
      
      F = zeros(6, numel(t));
      
    end
    
    
    function vF = variationImpl(obj, bdy, t, k, vk)
      %% VARIATIONIMPL
      
      
      
      vF = zeros(6, size(vk, 2), numel(t));
      
    end
    
  end
  
end
