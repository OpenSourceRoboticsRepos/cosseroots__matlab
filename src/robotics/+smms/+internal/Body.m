classdef ( Abstract , Hidden ) Body < smms.internal.InternalAccess
  %% BODY
  
  
  
  %% PUBLIC READ-ONLY PROPERTIES
  properties ( SetAccess = {?smms.internal.InternalAccess} )
    
    Name (1, :) char
    
    SpatialInertiaMatrix (6, 6) double
    
    Visual (1, :) cell  = cell(1, 0)
    
  end
  
  
  
  %% INTERNAL PROPERTIES
  properties ( Access = private )
    
    IsSetup (1, 1) logical = false
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Body()
      %% BODY
      
      
      
      obj@smms.internal.InternalAccess();
      
      obj.IsSetup = false;
      
    end
    
  end
  
  
  
  %% SETTERS
  methods
    
    function set.Name(obj, v)
      %% SET.NAME
      
      
      
      obj.Name = convertStringsToChars(v);
      
    end
    
  end
  
  
  
  %% PUBLIC FINAL METHODS
  methods ( Sealed )
    
    function setup(obj)
      %% SETUP
      
      
      
      if ~obj.IsSetup
        setupImpl(obj);
        
        obj.IsSetup = true;
        
      end
      
    end
    
    
    function reset(obj)
      %% RESET
      
      
      
      resetImpl(obj);
      obj.IsSetup = false;
      
    end
    
  end
  
  
  
  %% PROTECTED FINAL METHODS
  methods ( Sealed , Access = {?smms.internal.InternalAccess} )
    
    function init(obj)
      %% INIT
      
      
      
      initImpl(obj);
      
    end
    
    
    function setProperties(obj, nargs, varargin)
      %% SETPROPERTIES
      %
      % SETPROPERTIES(OBJ, NARGS, NAME1, VALUE1, ...) provides the name-value
      % pair inputs to the System object™ constructor. Use this syntax if every
      % input must specify both name and value.
      %
      % SETPROPERTIES(OBJ, NARGS, ARG1, ..., ARGN, PROPNAME1, ..., PROPNAMEN)
      % provides the value-only inputs, which you can follow with the name-value
      % pair inputs to the System object during object construction. Use this
      % syntax if you want to allow users to specify one or more inputs by their
      % values only.
      
      
      
      % Get given arguments and the required properties
      args   = varargin(1:nargs);
      rprops = varargin((nargs + 1):end);
      
      % Check we have at least as many arguments as required properties
      if numel(args) < numel(rprops)
        throwAsCaller(MException( ...
            'MATLAB:narginchk:NotEnoughInputs' ...
            , 'Incorrect number of name/value pairs. Got %d %s, require at least require at least %d.' ...
            , numel(args) ...
            , pluralize(numel(rprops), 'argument') ...
            , numel(rprops) ...
          ));
      end
      
      % Process required arguments
      while numel(rprops) > 0 && numel(args) > 0
        % Get current property
        rprop = rprops{1};
        rprops(1) = [];
        
        % Get value
        rval = args{1};
        args(1) = [];
        
        % Set property
        obj.(rprop) = rval;
        
      end
      
      % Check we have an even number of arguments
      if mod(numel(args), 2) > 0
        throwAsCaller(MException('MATLAB:narginchk:NotEnoughInputs', 'Incorrect number of name/value pairs. Must be an even number.'));
      end
      
      % Loop over all remaining arguments (which may also be Name/Value pairs of
      % required arguments
      while numel(args) > 0
        % Get name of Name/Value pair
        nvname = args{1};
        nvval = args{2};
        args([1,2]) = [];
        
        % Set property
        try
          obj.(nvname) = nvval;
        catch me
          throwAsCaller(me);
        end
        
      end
      
    end
    
  end
  
  
  
  %% ABSTRACT PROTECTED METHODS
  methods ( Access = protected )
    
    function varargout = setupImpl(~, varargin)
      %% SETUPIMPL
    end
    
    
    function varargout = resetImpl(~, varargin)
      %% RESETIMPL
    end
    
    
    function initImpl(~)
      %% INITIMPL
    end
    
  end
  
end
