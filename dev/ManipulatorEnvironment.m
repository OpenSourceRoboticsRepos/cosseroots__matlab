classdef ManipulatorEnvironment < Environment
  %% MANIPULATORENVIRONMENT
  
  
  
  %% INTERNAL PROPERTIES
  properties ( Nontunable )
    
    Callback
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = ManipulatorEnvironment(varargin)
      %% MANIPULATORENVIRONMENT
      
      
      setProperties(obj, nargin, varargin{:}, 'Callback');
      
    end
    
  end
  
  
  
  %% CONCRETE IMPLEMENTATION METHODS
  methods ( Access = protected )
    
    function fext = stepImpl(obj, t, q, ~)
      %% STEPIMPL
      
      
      % Reconstruct position of bodies
      Tb = forwardRNEA(obj.Parent.Tree, q);
      
      % Time when to apply force
      t0 = 1.0;
      % Transition time to apply maximum force
      T = 3;
      
      % Get displacement of distal body
      TZ = trvec2tform(tform2trvec(Tb(:,:,1)));
      
      % Constant force in global Z direction. No need for transformation into
      % the distal body's position as force expressed is the same in base-link
      % and tip-link coordinates
      fext = permute(Ad(tform2inv(TZ)), [2, 1, 3]) * obj.Callback(t);
      
    end
    
  end
  
end
