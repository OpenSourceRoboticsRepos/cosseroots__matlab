classdef SMMS < smms.internal.InternalAccess
  %% SMMS
  
  
  
  %% PUBLIC DEPENDENT PROPERTIES
  properties ( Dependent )
    
    HomePosition
    
  end
  
  
  
  %% PUBLIC READ-ONLY PROPERTIES
  properties ( SetAccess = protected )
    
    % Number of bodies in tree
    NumBody (1, 1) double
    
    % Ground object
    Ground (1, :) %{mustBeA(Ground, 'Base')} = []
    
    % Cell arrays of all bodies and joints
    Body  (1, :) cell
    Joint (1, :) cell
    
    % Total position and velocity number of tree
    PositionNumber (1, 1) double
    VelocityNumber (1, 1) double
    
    % Map of position indices of each body (row === body)
    PositionMap (:, 2) double
    
    % Map of velocity/acceleration indices of each body (row === body)
    VelocityMap (:, 2) double
    
    % Map of body index to parent index
    Parent   (1, :) double
    % Map of parent index to child indices
    Children (:, :) double
    
  end
  
  
  
  %% INTERNAL PROPERTIES
  properties ( Access = private )
    
    IsSetup (1, 1) logical = false
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = SMMS()
      %% SMMS
      
      
      
      obj@smms.internal.InternalAccess();
      
      obj.Ground = Base();
      
    end
    
  end
  
  
  
  %% TREE MANIPULATION METHODS
  methods ( Sealed )
    
    function addBody(obj, body, parent)
      %% ADDBODY
      
      
      
      % Parent given as object handle, so extract its name
      if isa(parent, 'RigidBody')
        pname = parent.Name;
      
      % Parent given either as char or integer
      else
        pname = parent;
      end
      
      % Parent given as char
      if ischar(pname)
        % Find parent index
        pid = findBodyByName(obj, pname);
      
      % Otherwise, keep value directly
      else
        pid = pname;
        
      end
      
      % Check if parent found
      if pid < 0
        error('SMMS:ADDBODY:BodyNotFound', 'No body found with name %s.', pname);
      end
      
      % Place body into array of bodies
      bid = obj.NumBody + 1;
      obj.Body{bid}  = body;
      obj.Joint{bid} = body.Joint;
      
      % Update indices
      obj.Parent(bid)       = pid;
      if pid > 0
        obj.Children(pid,bid) = 1;
      end
      
      % Create new maps
      obj.PositionMap(bid,:) = obj.PositionNumber + [ 1 , body.Joint.PositionNumber ];
      obj.VelocityMap(bid,:) = obj.VelocityNumber + [ 1 , body.Joint.VelocityNumber ];
      
      % And update counters
      obj.PositionNumber = obj.PositionNumber + body.Joint.PositionNumber;
      obj.VelocityNumber = obj.VelocityNumber + body.Joint.VelocityNumber;
      obj.NumBody = obj.NumBody + 1;
      
    end
    
  end
  
  
  
  %% SETTERS
  methods
    
    function set.HomePosition(obj, v)
      %% SET.HOMEPOSITION
      
      
      
      % Loop over each body
      for ib = 1:obj.NumBody
        % Only process if body has DoF
        if obj.Body{ib}.Joint.PositionNumber > 0
          obj.Body{ib}.Joint.HomePosition = v(pb(1):pb(2));
          
        end
        
      end
      
    end
    
  end
  
  
  
  %% GETTERS
  methods
    
    function q = get.HomePosition(obj)
      %% GET.HOMEPOSITION
      
      
      
      % Initialize array
      q = zeros(obj.PositionNumber, 1);
      
      % Loop over each body
      for ib = 1:obj.NumBody
        % Only process if body has DoF
        if obj.Body{ib}.Joint.PositionNumber > 0
          pb = obj.PositionMap(ib,:);
          q(pb(1):pb(2)) = obj.Body{ib}.Joint.HomePosition;
          
        end
        
      end
      
    end
    
  end
  
  
  
  %% SEALED METHODS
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
  
  
  
  %% INTERNAL METHODS
  methods ( Access = protected )
    
    function setupImpl(obj)
      %% SETUPIMPL
      
      
      
      % Set up each joint
      for ib = 1:obj.NumBody
        setup(obj.Joint{ib});
      end
      
    end
    
    
    function resetImpl(obj)
      %% RESETIMPL
      
      
      
      % Set up each joint
      for ib = 1:obj.NumBody
        reset(obj.Joint{ib});
      end
      
    end
    
    function bid = findBodyByHandle(obj, parent)
      %% FINDBODYBYHANDLE
      
      
      
      bid = findBodyByName(obj, parent.Name);
      
    end
    
    
    function bid = findBodyByName(obj, bname)
      %% FINDBODYBYNANE
      
      
      
      % Default output: not found
      bid = missing;
      
      % Check if base is requested
      if strcmp(obj.Ground.Name, bname)
        bid = 0;
        return
      end
      
      % Loop over each body
      for ib = 1:obj.NumBody
        % If names match
        if strcmp(obj.Body{ib}.Name, bname)
          % Break out of loop
          bid = ib;
          break;
          
        end
        
      end
      
    end
    
  end
  
end
