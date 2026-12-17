import sys
from awsglue.transforms import *
from awsglue.utils import getResolvedOptions
from pyspark.context import SparkContext
from awsglue.context import GlueContext
from awsglue.job import Job
import pyspark.sql.functions as func

## @params: [TempDir, JOB_NAME]
args = getResolvedOptions(sys.argv, ['TempDir','JOB_NAME'])

sc = SparkContext()
glueContext = GlueContext(sc)
spark = glueContext.spark_session
job = Job(glueContext)
job.init(args['JOB_NAME'], args)

# Step 1: Read from the table in the data catalog
## @type: DataSource
## @args: [database = "${catalog_database_name}", table_name = "signatures", transformation_ctx = "datasource0"]
## @return: datasource0
## @inputs: []
datasource0 = glueContext.create_dynamic_frame.from_catalog(database = "${catalog_database_name}", table_name = "signatures", transformation_ctx = "datasource0")

# Step 2: Identify the latest partition in the data catalog.
#         This will correspond to the latest full export, stamped with the date.
#         Create a new DynamicFrame to read only that partition from the catalog.
## @type: DataSource
## @args: [database = "${catalog_database_name}", table_name = "signatures", push_down_predicate= f"(partition_0 == {latestpartition})", transformation_ctx = "datasource1"]
## @return: datasource1
## @inputs: []
latestpartition = datasource0.toDF().agg(func.max("partition_0").alias("last_partition")).collect()[0]["last_partition"]
datasource1 = glueContext.create_dynamic_frame.from_catalog(
    database = "${catalog_database_name}",
    table_name = "signatures",
    push_down_predicate = f"(partition_0 == {latestpartition})",
    transformation_ctx = "datasource1")

# Step 3: Map the columns in the data catalog / S3 bucket to the columns we want in Redshift
## @type: ApplyMapping
## @args: [mapping = [("petition_id", "bigint", "petition_id", "integer"), ("email", "string", "email", "character varying(255)"), ("first_name", "string", "first_name", "character varying(255)"), ("last_name", "string", "last_name", "character varying(255)"), ("phone_number", "string", "phone_number", "character varying(255)"), ("postcode", "string", "postcode", "character varying(255)"), ("created_at", "string", "created_at", "timestamp"), ("join_organisation", "string", "join_organisation", "boolean"), ("deleted_at", "string", "deleted_at", "timestamp"), ("unsubscribe_at", "string", "unsubscribe_at", "timestamp"), ("member_id", "bigint", "member_id", "integer"), ("additional_fields", "string", "additional_fields", "character varying"), ("cached_organisation_slug", "string", "cached_organisation_slug", "character varying(255)"), ("source", "string", "source", "character varying(255)"), ("new_member", "string", "new_member", "boolean"), ("external_action_id", "string", "external_action_id", "character varying(255)"), ("locale", "string", "locale", "character varying(5)"), ("bucket", "string", "bucket", "character varying(255)"), ("country", "string", "country", "character varying(255)"), ("updated_at", "string", "updated_at", "timestamp"), ("join_list_suppressed", "string", "join_list_suppressed", "boolean"), ("old_daisy_chain_used", "string", "old_daisy_chain_used", "character varying(50)"), ("from_embed", "string", "from_embed", "boolean"), ("confirmation_token", "string", "confirmation_token", "character varying(255)"), ("confirmed_at", "string", "confirmed_at", "timestamp"), ("confirmation_sent_at", "string", "confirmation_sent_at", "timestamp"), ("last_signed_at", "string", "last_signed_at", "timestamp"), ("confirmed_reason", "string", "confirmed_reason", "character varying"), ("synced_to_crm_at", "string", "synced_to_crm_at", "timestamp"), ("daisy_chain_experiment_slug", "string", "daisy_chain_experiment_slug", "character varying"), ("from_one_click", "string", "from_one_click", "boolean"), ("eu_data_processing_consent", "string", "eu_data_processing_consent", "boolean"), ("consent_content_version_id", "string", "consent_content_version_id", "bigint"), ("daisy_chain_id_used", "bigint", "daisy_chain_id_used", "bigint"), ("email_opt_in_type_id", "bigint", "email_opt_in_type_id", "bigint"), ("facebook_id", "string", "facebook_id", "character varying"), ("utm_params", "string", "utm_params", "character varying"), ("postcode_id", "bigint", "postcode_id", "bigint"), ("referring_share_click_id", "bigint", "referring_share_click_id", "integer"), ("opt_in_sms", "string", "opt_in_sms", "boolean"), ("sms_opt_in_type_id", "string", "sms_opt_in_type_id", "bigint"), ("recaptcha_score", "string", "recaptcha_score", "decimal(3,2)"), ("new_mobile_subscriber", "string", "new_mobile_subscriber", "boolean"), ("external_ids", "string", "external_ids", "character varying"), ("id", "bigint", "id", "bigint"), ("partnership_opt_ins", "string", "partnership_opt_ins", "character varying"), ("after_action", "string", "after_action", "character varying"), ("unsubscribe_token", "string", "unsubscribe_token", "character varying"), ("user_agent", "string", "user_agent", "character varying"), ("user_ip", "string", "user_ip", "character varying")], transformation_ctx = "applymapping1"]
## @return: applymapping1
## @inputs: [frame = datasource1]
applymapping1 = ApplyMapping.apply(
    frame = datasource1,
    mappings = [
      ("petition_id", "bigint", "petition_id", "integer"),
      ("email", "string", "email", "character varying(255)"),
      ("first_name", "string", "first_name", "character varying(255)"),
      ("last_name", "string", "last_name", "character varying(255)"),
      ("phone_number", "string", "phone_number", "character varying(255)"),
      ("postcode", "string", "postcode", "character varying(255)"),
      ("created_at", "string", "created_at", "timestamp"),
      ("join_organisation", "string", "join_organisation", "boolean"),
      ("deleted_at", "string", "deleted_at", "timestamp"),
      ("unsubscribe_at", "string", "unsubscribe_at", "timestamp"),
      ("member_id", "bigint", "member_id", "integer"),
      ("additional_fields", "string", "additional_fields", "character varying"),
      ("cached_organisation_slug", "string", "cached_organisation_slug", "character varying(255)"),
      ("source", "string", "source", "character varying(255)"),
      ("new_member", "string", "new_member", "boolean"),
      ("external_action_id", "string", "external_action_id", "character varying(255)"),
      ("locale", "string", "locale", "character varying(5)"),
      ("bucket", "string", "bucket", "character varying(255)"),
      ("country", "string", "country", "character varying(255)"),
      ("updated_at", "string", "updated_at", "timestamp"),
      ("join_list_suppressed", "string", "join_list_suppressed", "boolean"),
      ("old_daisy_chain_used", "string", "old_daisy_chain_used", "character varying(50)"),
      ("from_embed", "string", "from_embed", "boolean"),
      ("confirmation_token", "string", "confirmation_token", "character varying(255)"),
      ("confirmed_at", "string", "confirmed_at", "timestamp"),
      ("confirmation_sent_at", "string", "confirmation_sent_at", "timestamp"),
      ("last_signed_at", "string", "last_signed_at", "timestamp"),
      ("confirmed_reason", "string", "confirmed_reason", "character varying"),
      ("synced_to_crm_at", "string", "synced_to_crm_at", "timestamp"),
      ("daisy_chain_experiment_slug", "string", "daisy_chain_experiment_slug", "character varying"),
      ("from_one_click", "string", "from_one_click", "boolean"),
      ("eu_data_processing_consent", "string", "eu_data_processing_consent", "boolean"),
      ("consent_content_version_id", "string", "consent_content_version_id", "bigint"),
      ("daisy_chain_id_used", "bigint", "daisy_chain_id_used", "bigint"),
      ("email_opt_in_type_id", "bigint", "email_opt_in_type_id", "bigint"),
      ("facebook_id", "string", "facebook_id", "character varying"),
      ("utm_params", "string", "utm_params", "character varying"),
      ("postcode_id", "bigint", "postcode_id", "bigint"),
      ("referring_share_click_id", "bigint", "referring_share_click_id", "integer"),
      ("opt_in_sms", "string", "opt_in_sms", "boolean"),
      ("sms_opt_in_type_id", "string", "sms_opt_in_type_id", "bigint"),
      ("recaptcha_score", "string", "recaptcha_score", "decimal(3,2)"),
      ("new_mobile_subscriber", "string", "new_mobile_subscriber", "boolean"),
      ("external_ids", "string", "external_ids", "character varying"),
      ("id", "bigint", "id", "bigint"),
      ("partnership_opt_ins", "string", "partnership_opt_ins", "character varying"),
      ("after_action", "string", "after_action", "character varying"),
      ("unsubscribe_token", "string", "unsubscribe_token", "character varying"),
      ("user_agent", "string", "user_agent", "character varying"),
      ("user_ip", "string", "user_ip", "character varying")
    ],
    transformation_ctx = "applymapping1")


# Step 4: Deal with column types that aren't consistent
## @type: ResolveChoice
## @args: [choice = "make_cols", transformation_ctx = "resolvechoice2"]
## @return: resolvechoice2
## @inputs: [frame = applymapping1]
resolvechoice2 = ResolveChoice.apply(frame = applymapping1, choice = "make_cols", transformation_ctx = "resolvechoice2")

# Step 5: Write the transformed data into Redshift, replacing whatever data was in the redshift table previously
## @type: DataSink
## @args: [catalog_connection = "${redshift_connection_name}", connection_options = {"dbtable": "signatures", "database": "${redshift_database_name}"}, redshift_tmp_dir = TempDir, transformation_ctx = "datasink4"]
## @return: datasink4
## @inputs: [frame = resolvechoice2]
datasink4 = glueContext.write_dynamic_frame.from_jdbc_conf(
    frame = resolvechoice2,
    catalog_connection = "${redshift_connection_name}",
    connection_options = {"preactions": "truncate table ${redshift_schema}.signatures;",
                          "dbtable": "${redshift_schema}.signatures",
                          "database": "${redshift_database_name}"},
    redshift_tmp_dir = args["TempDir"], transformation_ctx = "datasink4")

job.commit()
