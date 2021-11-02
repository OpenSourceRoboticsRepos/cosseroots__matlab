classdef RodElasticityModel
  %% RODELASTICITYMODEL
  
  
  
  %% ENUMERATION OBJECTS
  enumeration
    
    CosseratBeam ( ...
        [ eye(6, 6) ; zeros(0, 0) ] ...
      , [ zeros(6, 6) ; eye(0, 0) ] ...
    )
    
    ExtensibleKirchhoff ( ...
        [ eye(4, 4) ; zeros(2, 4) ] ...
      , [ zeros(4, 4) ; eye(2, 4) ] ...
    )
    
    InextensibleKirchhoff ( ...
        [ eye(3, 3) ; zeros(3, 3) ] ...
      , [ zeros(3, 3) ; eye(3, 3) ] ...
    )
    
    ReissnerBeam ( ...
        [ eye(6, 6) ; zeros(0, 0) ] ...
      , [ zeros(6, 6) ; eye(0, 0) ] ...
    )
    
  end
  
  
  
  %% READ-ONLY PROPERTIES
  properties ( SetAccess = immutable )
    
    B
    
    Bbar
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = RodElasticityModel(B, Bbar)
      %% RODELASTICITYMODEL
      
      
      
      obj.B = B;
      obj.Bbar = Bbar;
      
    end
    
  end
  
end
