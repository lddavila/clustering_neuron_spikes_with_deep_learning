function [cell_array_of_unclustered_context,cell_array_of_clustered_context] = get_out_context(current_table,blind_pass_table,options)
arguments
    current_table table
    blind_pass_table table
    options.method = "vertical"
end
cell_array_of_unclustered_context = cell(height(current_table),1);
cell_array_of_clustered_context = cell(height(current_table),1);
for i=1:height(current_table)
    compare_cluster = current_table(i,:);
    comp_z = compare_cluster.("Z Score");
    comp_tetr = compare_cluster.Tetrode;
    comp_rec_label = compare_cluster.rec_label;

    if options.method == "vertical" %get all other instances of this tetrode
        c1 = blind_pass_table{:,"Tetrode"} == comp_tetr;
        c2 = blind_pass_table{:,"rec_label"} == comp_rec_label;
        other_clusters = blind_pass_table(c1 & c2,:);

    elseif options.method == "horizontal" %get only the instances of this tetrode which occur at the same z score
        c1 = blind_pass_table{:,"Tetrode"} == comp_tetr;
        c2 = blind_pass_table{:,"rec_label"} == comp_rec_label;
        c3 = blind_pass_table{:,"Z Score"} == comp_z;
        other_clusters = blind_pass_table(c1 & c2 & c3,:);
        

    end

    %remove the reference cluster from other clusters
    other_clusters(other_clusters.("Z Score") == comp_z & other_clusters.rec_label == comp_rec_label & other_clusters.Tetrode == comp_tetr,:) = [];
    
    aligned = load(compare_cluster{1,"fp_to_aligned"});
    aligned = aligned.data_to_save;
    other_cluster_idx = other_clusters.cluster_idx;
    ref_cluster_idx = compare_cluster{1,"cluster_idx"}{1};
    try
        [cell_array_of_unclustered_context{i},cell_array_of_clustered_context{i}] = get_mahal_context_of_other_data_on_tetrode(aligned,ref_cluster_idx,other_cluster_idx);
    catch
        disp("Errored for row ")
        disp(compare_cluster(:,["rec_label","Z Score","Tetrode","Cluster","cluster_size"]));
    end
end
end