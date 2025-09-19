include: "/shared/views/base/order_report_base.view.lkml"

view: order_report_for_completion_trend {
  extends: [order_report_base]
  label: "完成推移"

  dimension: order_common_id {
    hidden: no
  }

  dimension: contract_milestone_date {
    hidden: no
  }

  dimension: contract_milestone_planned_date {
    hidden: no
  }

  dimension: contract_milestone_actual_date {
    hidden: no
  }

  dimension: started_milestone_date {
    hidden: no
  }

  dimension: started_milestone_planned_date {
    hidden: no
  }

  dimension: started_milestone_actual_date {
    hidden: no
  }

  dimension: completed_milestone_date {
    hidden: no
  }

  dimension: completed_milestone_month {
    type: date_month
    group_label: "完成日"
    group_item_label: "月"
    label: "完成月"
    description: "完成日(実績があれば実績、なければ予定)"
    convert_tz: no
    datatype: date
    sql: ${TABLE}.completed_milestone_date ;;
  }
  dimension: completed_milestone_planned_date {
    hidden: no
  }

  dimension: completed_milestone_actual_date {
    hidden: no
  }

  dimension: delivery_milestone_date {
    hidden: no
  }

  dimension: delivery_milestone_planned_date {
    hidden: no
  }

  dimension: delivery_milestone_actual_date {
    hidden: no
  }

  dimension: completion_state {
    type: string
    label: "完成ステータス"
    description: "完成ステータス"
    sql:
      case
        when ${completed_milestone_actual_date} is not null then '実績'
        when ${completed_milestone_date} is null then '未入力'
        else '予定'
        end ;;
    order_by_field: completion_state_position
  }

  dimension: completion_state_position {
    type: number
    label: "完成ステータスの並び順"
    description: "完成ステータスの並び順"
    hidden: yes
    sql:
      case
        when ${completion_state} = "実績" then 1
        when ${completion_state} = "予定" then 2
        else 3
        end ;;
  }

  dimension: working_sales_price {
    hidden: no
  }

  dimension: working_gross_profit {
    hidden: no
  }

  dimension: working_gross_profit_rate {
    hidden: no
  }

  ##本来ならbaseで変更したいがドリルダウンセットを作成することを検討しているため、
  ##いったんこのダッシュボードのみで変更しておく

  dimension: label_1st_contents_concatenated {
    label: "案件ラベル1"
  }

  dimension: label_2nd_contents_concatenated {
    label: "案件ラベル2"
  }

  dimension: label_3rd_contents_concatenated {
    label: "案件ラベル3"
  }

  dimension: label_4th_contents_concatenated {
    label: "案件ラベル4"
  }

  dimension: label_5th_contents_concatenated {
    label: "案件ラベル5"
  }

  measure: completion_count_a {
    type: count
    label: "完成数"
    drill_fields: [drill_fields_a*]
    filters: [completed_milestone_date: "NOT NULL"]
  }

  measure: completion_count_b {
    type: count
    label: "完成数"
    drill_fields: [drill_fields_b*]
    filters: [completed_milestone_date: "NOT NULL"]
  }

  measure: completion_not_entered_count_a {
    type: count
    label: "完成日未入力案件数"
    description: "案件フローが「着工前」「進行中」「完工精算前」かつ「完成日が未入力」の件数"
    drill_fields: [drill_fields_a*]
    filters: [completed_milestone_date: "NULL",order_state: "着工前,進行中,完工（精算前）"]
  }

  measure: completion_not_entered_count_b {
    type: count
    label: "完成日未入力案件数"
    description: "案件フローが「着工前」「進行中」「完工精算前」かつ「完成日が未入力」の件数"
    drill_fields: [drill_fields_b*]
    filters: [completed_milestone_date: "NULL",order_state: "着工前,進行中,完工（精算前）"]
  }

  measure: completion_sales_price{
    type: sum
    label: "完成売上高"
    description: "完成売上高"
    sql:
      {% if unit_param._parameter_value == "K" %}
        ${working_sales_price} / 1000
      {% elsif unit_param._parameter_value == "10K" %}
        ${working_sales_price} / 10000
      {% else %}
        ${working_sales_price}
      {% endif %} ;;
    html:
      <a href="#drillmenu" target="_self">
      {% if unit_param._parameter_value == "0" %}
      <span style="color:#4A80BC;">{{rendered_value}}<font size="5"> 円</font></span>
      {% elsif unit_param._parameter_value == "K" %}
      <span style="color:#4A80BC;">{{rendered_value}}<font size="5"> 千円</font></span>
      {% else %}
      <span style="color:#4A80BC;">{{rendered_value}}<font size="5"> 万円</font></span>
      {% endif %}
      </a>
    ;;
    drill_fields: [drill_fields_a*]
    filters: [completed_milestone_date: "NOT NULL"]
    value_format: "#,##0"
  }

  parameter: stack_column_param_a {
    type: unquoted
    label: "集計区分切替"
    allowed_value: {
      label: "案件種別"
      value: "order_vary"
    }
    allowed_value: {
      label: "案件フロー"
      value: "order_state"
    }
    allowed_value: {
      label: "案件ワークフロー"
      value: "order_workflow"
    }
    allowed_value: {
      label: "主担当店舗"
      value: "main_rep_user_group_name"
    }
    allowed_value: {
      label: "主担当"
      value: "main_rep_user_name"
    }
    allowed_value: {
      label: "完成ステータス"
      value: "completion_state"
    }
    allowed_value: {
      label: "営業"
      value: "sales_member"
    }
    allowed_value: {
      label: "設計"
      value: "designer_member"
    }
    allowed_value: {
      label: "工事"
      value: "construction_worker_member"
    }
    allowed_value: {
      label: "案件ラベル1"
      value: "label_1"
    }
    allowed_value: {
      label: "案件ラベル2"
      value: "label_2"
    }
    allowed_value: {
      label: "案件ラベル3"
      value: "label_3"
    }
    allowed_value: {
      label: "案件ラベル4"
      value: "label_4"
    }
    allowed_value: {
      label: "案件ラベル5"
      value: "label_5"
    }
  }

  parameter: stack_column_param_b {
    type: unquoted
    label: "集計区分切替"
    allowed_value: {
      label: "案件種別"
      value: "order_vary"
    }
    allowed_value: {
      label: "案件フロー"
      value: "order_state"
    }
    allowed_value: {
      label: "営業"
      value: "sales_member"
    }
    allowed_value: {
      label: "設計"
      value: "designer_member"
    }
    allowed_value: {
      label: "工事"
      value: "construction_worker_member"
    }
    allowed_value: {
      label: "案件ラベル1"
      value: "label_1"
    }
    allowed_value: {
      label: "案件ラベル2"
      value: "label_2"
    }
    allowed_value: {
      label: "案件ラベル3"
      value: "label_3"
    }
    allowed_value: {
      label: "案件ラベル4"
      value: "label_4"
    }
    allowed_value: {
      label: "案件ラベル5"
      value: "label_5"
    }
  }

  parameter: aggregate_column_param {
    type: unquoted
    label: "集計対象切替"
    allowed_value: {
      label: "完成数"
      value: "completion_count_a"
    }
    allowed_value: {
      label: "完成売上高"
      value: "completion_sales_price"
    }
  }

  parameter: unit_param {
    type: unquoted
    label: "金額表記単位"
    allowed_value: {
      label: "円"
      value: "0"
    }
    allowed_value: {
      label: "千円"
      value: "K"
    }
    allowed_value: {
      label: "万円"
      value: "10K"
    }
  }

  dimension: stack_column_a {
    label: "集計区分"
    type: string
    sql:
      {% if stack_column_param_a._parameter_value == "order_vary"  %}
        ${order_vary}
      {% elsif stack_column_param_a._parameter_value == "order_state"  %}
        ${order_state}
      {% elsif stack_column_param_a._parameter_value == "order_workflow"  %}
        ${order_workflow}
      {% elsif stack_column_param_a._parameter_value == "main_rep_user_group_name"  %}
        ${main_rep_user_group_name_completion}
      {% elsif stack_column_param_a._parameter_value == "main_rep_user_name"  %}
        ${main_rep_user_name_completion}
      {% elsif stack_column_param_a._parameter_value == "completion_state" %}
        ${completion_state}
      {% elsif stack_column_param_a._parameter_value == "sales_member" %}
        ${unnest_sales_member.sales_member_name}
      {% elsif stack_column_param_a._parameter_value == "designer_member" %}
        ${unnest_designer_member.designer_member_name}
      {% elsif stack_column_param_a._parameter_value == "construction_worker_member" %}
        ${unnest_construction_worker_member.construction_worker_member_name}
      {% elsif stack_column_param_a._parameter_value == "label_1" %}
        ${unnest_label_1st_contents.1st_contents_name}
      {% elsif stack_column_param_a._parameter_value == "label_2" %}
        ${unnest_label_2nd_contents.2nd_contents_name}
      {% elsif stack_column_param_a._parameter_value == "label_3" %}
        ${unnest_label_3rd_contents.3rd_contents_name}
      {% elsif stack_column_param_a._parameter_value == "label_4" %}
        ${unnest_label_4th_contents.4th_contents_name}
      {% else %}
        ${unnest_label_5th_contents.5th_contents_name}
      {% endif %} ;;
    order_by_field: stack_column_sort_field_a
    label_from_parameter: stack_column_param_a
  }

  dimension: stack_column_sort_field_a {
    type: number
    label: "集計区分 順序"
    hidden: yes
    sql:
      {% if stack_column_param_a._parameter_value == "order_vary"  %}
        ${order_vary_position}
      {% elsif stack_column_param_a._parameter_value == "order_state"  %}
        ${order_state_position}
      {% elsif stack_column_param_a._parameter_value == "order_workflow"  %}
        ${order_workflow_position}
      {% elsif stack_column_param_a._parameter_value == "main_rep_user_group_name"  %}
        ${main_rep_user_group_position}
      {% elsif stack_column_param_a._parameter_value == "main_rep_user_name"  %}
        ${main_rep_user_position}
      {% elsif stack_column_param_a._parameter_value == "completion_state" %}
        ${completion_state_position}
      {% elsif stack_column_param_a._parameter_value == "sales_member" %}
        ${unnest_sales_member.sales_member_position}
      {% elsif stack_column_param_a._parameter_value == "designer_member" %}
        ${unnest_designer_member.designer_member_position}
      {% elsif stack_column_param_a._parameter_value == "construction_worker_member" %}
        ${unnest_construction_worker_member.construction_worker_member_position}
      {% elsif stack_column_param_a._parameter_value == "label_1" %}
        ${unnest_label_1st_contents.1st_contents_position}
      {% elsif stack_column_param_a._parameter_value == "label_2" %}
        ${unnest_label_2nd_contents.2nd_contents_position}
      {% elsif stack_column_param_a._parameter_value == "label_3" %}
        ${unnest_label_3rd_contents.3rd_contents_position}
      {% elsif stack_column_param_a._parameter_value == "label_4" %}
        ${unnest_label_4th_contents.4th_contents_position}
      {% else %}
        ${unnest_label_5th_contents.5th_contents_position}
      {% endif %}
    ;;
  }

  dimension: stack_column_b {
    label: "集計区分"
    type: string
    sql:
      {% if stack_column_param_b._parameter_value == "order_vary"  %}
        ${order_vary}
      {% elsif stack_column_param_b._parameter_value == "order_state" %}
        ${order_state}
      {% elsif stack_column_param_b._parameter_value == "sales_member" %}
        ${unnest_sales_member.sales_member_name}
      {% elsif stack_column_param_b._parameter_value == "designer_member" %}
        ${unnest_designer_member.designer_member_name}
      {% elsif stack_column_param_b._parameter_value == "construction_worker_member" %}
        ${unnest_construction_worker_member.construction_worker_member_name}
      {% elsif stack_column_param_b._parameter_value == "label_1" %}
        ${unnest_label_1st_contents.1st_contents_name}
      {% elsif stack_column_param_b._parameter_value == "label_2" %}
        ${unnest_label_2nd_contents.2nd_contents_name}
      {% elsif stack_column_param_b._parameter_value == "label_3" %}
        ${unnest_label_3rd_contents.3rd_contents_name}
      {% elsif stack_column_param_b._parameter_value == "label_4" %}
        ${unnest_label_4th_contents.4th_contents_name}
      {% else %}
        ${unnest_label_5th_contents.5th_contents_name}
      {% endif %}
    ;;
    order_by_field: stack_column_sort_field_b
    label_from_parameter: stack_column_param_b
  }

  dimension: stack_column_sort_field_b {
    type: number
    label: "集計区分 順序"
    hidden: yes
    sql:
      {% if stack_column_param_b._parameter_value == "order_vary"  %}
        ${order_vary_position}
      {% elsif stack_column_param_b._parameter_value == "order_state" %}
        ${order_state_position}
      {% elsif stack_column_param_b._parameter_value == "sales_member" %}
        ${unnest_sales_member.sales_member_position}
      {% elsif stack_column_param_b._parameter_value == "designer_member" %}
        ${unnest_designer_member.designer_member_position}
      {% elsif stack_column_param_b._parameter_value == "construction_worker_member" %}
        ${unnest_construction_worker_member.construction_worker_member_position}
      {% elsif stack_column_param_b._parameter_value == "label_1" %}
        ${unnest_label_1st_contents.1st_contents_position}
      {% elsif stack_column_param_b._parameter_value == "label_2" %}
        ${unnest_label_2nd_contents.2nd_contents_position}
      {% elsif stack_column_param_b._parameter_value == "label_3" %}
        ${unnest_label_3rd_contents.3rd_contents_position}
      {% elsif stack_column_param_b._parameter_value == "label_4" %}
        ${unnest_label_4th_contents.4th_contents_position}
      {% else %}
        ${unnest_label_5th_contents.5th_contents_position}
      {% endif %}
    ;;
  }

  dimension: aggregate_column_dim {
    type: number
    label: "集計対象(列)"
    sql:
    {% if aggregate_column_param._parameter_value == "completion_count_a" %}
      1
    {% elsif aggregate_column_param._parameter_value == "completion_sales_price" and unit_param._parameter_value == "K" %}
      ${working_sales_price} / 1000
    {% elsif aggregate_column_param._parameter_value == "completion_sales_price" and unit_param._parameter_value == "10K" %}
      ${working_sales_price} / 10000
    {% else %}
      ${working_sales_price}
    {% endif %}
    ;;
    hidden: yes
  }

  measure: aggregate_column_a {
    type: sum
    sql: ${aggregate_column_dim} ;;
    label_from_parameter: aggregate_column_param
    drill_fields: [drill_fields_a*]
    value_format: "#,##0"
  }

  set: drill_fields_a {
    fields: [
      id,
      order_common_id,
      order_name_erp,
      order_vary,
      order_state,
      order_workflow,
      main_rep_user_group_name,
      main_rep_user_name,
      completion_state,
      contract_milestone_planned_date,
      contract_milestone_actual_date,
      started_milestone_planned_date,
      started_milestone_actual_date,
      completed_milestone_planned_date,
      completed_milestone_actual_date,
      delivery_milestone_planned_date,
      delivery_milestone_actual_date,
      working_sales_price,
      working_gross_profit,
      working_gross_profit_rate
    ]
  }
  set: drill_fields_b {
    fields: [
      id,
      order_common_id,
      order_name,
      order_vary,
      order_state,
      contract_milestone_date,
      started_milestone_date,
      completed_milestone_date,
      delivery_milestone_date,
      sales_member_concatenated,
      designer_member_concatenated,
      construction_worker_member_concatenated,
      label_1st_contents_concatenated,
      label_2nd_contents_concatenated,
      label_3rd_contents_concatenated,
      label_4th_contents_concatenated,
      label_5th_contents_concatenated
    ]
  }
}
