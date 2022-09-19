classdef JointState < KinematicState
  %% JOINTSTATE
  
  
  
  %% STATIC CASTING METHODS
  methods ( Static )
    
    function b = cast(a, varargin)
      %% CAST
      
      
      
      if isa(a, 'JointState')
        b = a;
      
      elseif isa(a, 'KinematicState')
        b = JointState(state2pos(a), state2vel(a), state2acc(a));
        
      elseif isnumeric(a)
        % CAST(A, 'SPLIT', [ NP , NV , NA ]);
        if nargin > 2 && strcmp('split', varargin{1})
          % Get number of rows as column vector
          nrws = reshape(varargin{2}, [], 1);
          
          % Pad array a to have exactly NRWS rows
          a = padarray(a,  sum(nrws) - size(a, 1), 0, 'post');
          
          % Split A into the right number of row-packets
          c = mat2cell(a, nrws);
          
          % Create state with correct list of arguments
          b = JointState(c{:});
          
        % Just one argument, no need to split
        else
          b = JointState(a);
          
        end
        
      elseif iscell(a)
        b = cellfun(@(a_) JointState.cast(a_, 'JointState'), a, 'UniformOutput', false);
        % CAST({ A })
        if size(a, 2) == 1
          b = b{1};
        end
        
      else
        b = JointState();
        
      end
      
    end
    
  end
  
end
