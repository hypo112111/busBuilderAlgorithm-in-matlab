function Zbus = ZBusBuilder(Z)
    % ZBusBuilder constructs the impedance bus matrix
    % Z = [From To R X]
    % Output: Zbus (impedance bus matrix)

    % number of buses
    nb = max(max(Z(:,1:2))) + 1; 
    Zbus = zeros(nb,nb);


    connBus = zeros(1,nb);
    connBus(1,1) = 1;
    connImp = zeros(1,size(Z,1));

    % connect with reference
    for i = 1:size(Z, 1)
        if Z(i,1) == 0
            Zbus(Z(i,2),Z(i,2)) = complex(Z(i,3), Z(i,4));
            connBus(Z(i,2) + 1) = 1; 
            connImp(i) = 1;
        end
    end


    % complete the tree
    for i = 1:nb
        if connBus(i) == 0
            for k = 1:size(Z(:,1))
                if Z(k,2) + 1 == i
                    Zbus(Z(k,2),Z(k,2)) =  Zbus((Z(k,1)),(Z(k,1))) + complex(Z(k,3), Z(k,4));
                    for l = 1:(Z(k,2) - 1)
                        Zbus(Z(k,2),l) = Zbus(Z(k,1),l);
                        Zbus(l,Z(k,2)) = Zbus(l,Z(k,1));
                    end
                    connBus(i) = 1;
                    connImp(k) = 1;
                    break;
                end
            end
        end
    end
    
    
    % complete remaining links
    for k = 1:size(Z(:,1))
        if connImp(k) == 0
            Zbus(nb,nb) = complex(Z(k,3), Z(k,4)) + Zbus(Z(k,1),Z(k,1)) + Zbus(Z(k,2),Z(k,2)) - 2*Zbus(Z(k,1),Z(k,2));
            deltaZ = Zbus(:,Z(k,2)) - Zbus(:,Z(k,1));
            shift = (deltaZ.*transpose(deltaZ))/Zbus(nb,nb);
            Zbus = Zbus - shift;
            Zbus(nb,:) = 0;
            Zbus(:,nb) = 0;
        end
    end

    result = Zbus(1:nb-1,1:nb-1);
    Zbus = result;
end