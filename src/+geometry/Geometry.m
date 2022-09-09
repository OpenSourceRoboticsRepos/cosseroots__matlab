classdef Geometry < handle ...
    & matlab.mixin.SetGet
  %% GEOMETRY
  
  
  
  %% INTERNAL PROPERTIES
  properties ( Access = protected , PartialMatchPriority = 2 )
    
    Dimensions (1, :) double
  
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Geometry(varargin)
      %% GEOMETRY
      
      
      
      % Construct weekend
      obj@handle();
      obj@matlab.mixin.SetGet();
      
      % Set defaults
      set( ...
          obj ...
        , 'Dimensions', zeros(1, 0) ...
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
  
end

